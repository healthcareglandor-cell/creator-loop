import { mutation, query } from "./_generated/server";
import { v } from "convex/values";
import { refreshDailyLimits, requireProfile, todayKey } from "./profiles";

const dailyWatchRewardLimit = 20;

export const discovery = query({
  args: {},
  handler: async (ctx) => {
    const profile = await requireProfile(ctx);
    const videos = await ctx.db
      .query("videos")
      .withIndex("by_status", (q) => q.eq("status", "active"))
      .collect();

    return videos
      .filter((video) => video.ownerId !== profile._id)
      .map((video) => {
        const fit = (video.niche === profile.niche ? 10 : 0) +
          (video.language === profile.language ? 8 : 0);
        const trust = profile.trustScore / 10;
        const remainingBudget = video.remainingBudgetCredits ?? Math.max(25, video.boostCredits ?? 0);
        const completionRate = video.completionRate ?? 0;
        const sessionQuality = (video.avgSessionQualityScore ?? 0) / 10;
        const campaignWeight = Math.log1p(remainingBudget) * (video.engagementMode === "deep" ? 4 : video.engagementMode === "standard" ? 3 : 2);
        const randomTieBreaker = hashScore(video._id);
        return {
          ...video,
          feedScore: fit + trust + campaignWeight + completionRate * 10 + sessionQuality + randomTieBreaker,
        };
      })
      .sort((a, b) => b.feedScore - a.feedScore);
  },
});

export const recordInAppEngagement = mutation({
  args: {
    videoId: v.id("videos"),
    watchedSeconds: v.number(),
    requiredSeconds: v.number(),
    pageVisible: v.boolean(),
    cardFocused: v.boolean(),
    activeWatchSeconds: v.optional(v.number()),
    requiredWatchSeconds: v.optional(v.number()),
    completedAt: v.optional(v.string()),
    validationMethod: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const viewer = await refreshDailyLimits(ctx, await requireProfile(ctx));
    const video = await ctx.db.get(args.videoId);
    if (!video || video.status !== "active") throw new Error("Video is not active.");
    if (video.ownerId === viewer._id) throw new Error("Own videos are excluded.");
    const mode = video.engagementMode === "deep" || video.engagementMode === "standard"
      ? video.engagementMode
      : "quick";
    const requiredSeconds = video.requiredWatchSeconds ??
      requiredWatchSeconds(video.declaredDurationSeconds, mode);
    const creditCost = mode === "deep" ? 4 : mode === "standard" ? 2 : 1;
    const viewerReward = mode === "deep" ? 2 : 1;
    const remainingBudget = video.remainingBudgetCredits ?? Math.max(25, video.boostCredits ?? 0);

    const existing = await ctx.db
      .query("watch_history")
      .withIndex("by_viewer_video", (q) =>
        q.eq("viewerId", viewer._id).eq("videoId", video._id),
      )
      .unique();
    if (existing?.rewarded) return { rewarded: false, reason: "Already rewarded." };

    const activeSeconds = args.activeWatchSeconds ?? args.watchedSeconds;

    const valid = args.pageVisible &&
      args.cardFocused &&
      activeSeconds >= requiredSeconds &&
      viewer.dailyWatchRewardCount < dailyWatchRewardLimit &&
      (video.campaignStatus ?? "active") === "active" &&
      remainingBudget >= creditCost;

    const suspicious = !args.pageVisible || !args.cardFocused || activeSeconds < 5;

    await ctx.db.insert("watch_history", {
      videoId: video._id,
      viewerId: viewer._id,
      ownerId: video.ownerId,
      watchedSeconds: activeSeconds,
      requiredSeconds,
      pageVisible: args.pageVisible,
      cardFocused: args.cardFocused,
      rewarded: valid,
      suspicious,
      dayKey: todayKey(),
      activeWatchSeconds: activeSeconds,
      requiredWatchSeconds: requiredSeconds,
      completedAt: args.completedAt ?? new Date().toISOString(),
      validationMethod: args.validationMethod ?? "active_engagement",
      engagementMode: mode,
      creditCostCharged: valid ? creditCost : 0,
      viewerCreditsEarned: valid ? viewerReward : 0,
      visibleRatio: args.pageVisible ? 1 : 0,
      activeElapsedSeconds: activeSeconds,
      playerCurrentTimeSeconds: args.watchedSeconds,
      sessionQualityScore: Math.round(Math.min(1, activeSeconds / requiredSeconds) * 60 + (args.pageVisible ? 20 : 0) + (args.cardFocused ? 20 : 0)),
      qualified: valid,
    });

    if (!valid) return { rewarded: false, reason: "Engagement did not qualify." };

    await ctx.db.patch(viewer._id, {
      creditsBalance: viewer.creditsBalance + viewerReward,
      dailyWatchRewardCount: viewer.dailyWatchRewardCount + 1,
    });
    const delivered = (video.deliveredEngagements ?? video.inAppEngagements) + 1;
    const target = video.targetEngagements ?? delivered;
    const newRemainingBudget = Math.max(0, remainingBudget - creditCost);
    await ctx.db.patch(video._id, {
      inAppEngagements: video.inAppEngagements + 1,
      deliveredEngagements: delivered,
      remainingBudgetCredits: newRemainingBudget,
      campaignStatus: newRemainingBudget < creditCost || delivered >= target ? "completed" : "active",
      completionRate: target > 0 ? Math.min(1, delivered / target) : 1,
    });
    await ctx.db.insert("credit_transactions", {
      userId: viewer._id,
      amount: viewerReward,
      kind: "earned",
      reason: `${mode} in-app engagement`,
      relatedVideoId: video._id,
    });

    return { rewarded: true };
  },
});

function hashScore(value: string) {
  return [...value].reduce((sum, char) => sum + char.charCodeAt(0), 0) % 11;
}

function requiredWatchSeconds(durationSeconds: number, mode: "quick" | "standard" | "deep" = "standard") {
  const duration = Math.max(1, Math.floor(durationSeconds));
  let percentage = 0.2;
  let minSeconds = 120;
  let maxSeconds = 300;
  if (duration < 30) {
    percentage = 0.8;
    minSeconds = 8;
    maxSeconds = 22;
  } else if (duration < 60) {
    percentage = 0.7;
    minSeconds = 18;
    maxSeconds = 40;
  } else if (duration < 180) {
    percentage = 0.55;
    minSeconds = 35;
    maxSeconds = 90;
  } else if (duration <= 600) {
    percentage = 0.35;
    minSeconds = 75;
    maxSeconds = 180;
  }
  const base = Math.min(Math.ceil(duration * 0.9), Math.max(minSeconds, Math.min(Math.ceil(duration * percentage), maxSeconds)));
  const multiplier = mode === "deep" ? 1.4 : mode === "quick" ? 0.75 : 1;
  const cap = mode === "deep" ? 360 : mode === "standard" ? 240 : 120;
  return Math.min(cap, Math.ceil(base * multiplier));
}
