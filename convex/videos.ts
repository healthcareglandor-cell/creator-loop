import { mutation, query } from "./_generated/server";
import { v } from "convex/values";
import { refreshDailyLimits, requireAdmin, requireProfile } from "./profiles";

const dailySubmitLimit = 3;

export const mine = query({
  args: {},
  handler: async (ctx) => {
    const profile = await requireProfile(ctx);
    return await ctx.db
      .query("videos")
      .withIndex("by_owner", (q) => q.eq("ownerId", profile._id))
      .collect();
  },
});

export const submit = mutation({
  args: {
    videoUrl: v.string(),
    title: v.string(),
    niche: v.string(),
    language: v.string(),
    description: v.string(),
    requiredFeedback: v.boolean(),
    declaredDurationSeconds: v.number(),
  },
  handler: async (ctx, args) => {
    const profile = await refreshDailyLimits(ctx, await requireProfile(ctx));
    if (profile.dailySubmitCount >= dailySubmitLimit) {
      throw new Error("Daily submit limit reached.");
    }
    if (args.declaredDurationSeconds <= 0) {
      throw new Error("Enter a valid video duration.");
    }

    const videoId = extractYouTubeVideoId(args.videoUrl);
    if (!videoId) throw new Error("Only valid YouTube video or Shorts URLs are allowed.");

    const duplicate = await ctx.db
      .query("videos")
      .withIndex("by_video_id", (q) => q.eq("videoId", videoId))
      .first();
    if (duplicate) throw new Error("This video has already been submitted by a creator.");

    await ctx.db.patch(profile._id, {
      dailySubmitCount: profile.dailySubmitCount + 1,
    });

    return await ctx.db.insert("videos", {
      ownerId: profile._id,
      videoUrl: args.videoUrl,
      videoId,
      title: args.title,
      niche: args.niche,
      language: args.language,
      description: args.description,
      status: "active",
      requiredFeedback: args.requiredFeedback,
      declaredDurationSeconds: args.declaredDurationSeconds,
      inAppEngagements: 0,
      reportsCount: 0,
      boostCredits: 0,
    });
  },
});

export const spendBoostCredit = mutation({
  args: {
    videoId: v.id("videos"),
    credits: v.number(),
  },
  handler: async (ctx, args) => {
    const profile = await requireProfile(ctx);
    const video = await ctx.db.get(args.videoId);
    if (!video || video.ownerId !== profile._id) {
      throw new Error("Only the owner can boost this video.");
    }
    if (args.credits < 1 || profile.creditsBalance < args.credits) {
      throw new Error("Not enough exposure credits.");
    }

    await ctx.db.patch(profile._id, {
      creditsBalance: profile.creditsBalance - args.credits,
    });
    await ctx.db.patch(video._id, {
      boostCredits: video.boostCredits + args.credits,
    });
    await ctx.db.insert("boosts", {
      userId: profile._id,
      videoId: video._id,
      creditsSpent: args.credits,
      active: true,
    });
    await ctx.db.insert("credit_transactions", {
      userId: profile._id,
      amount: -args.credits,
      kind: "spent",
      reason: "Boost inside CreatorLoop",
      relatedVideoId: video._id,
    });
  },
});

export const moderate = mutation({
  args: {
    videoId: v.id("videos"),
    status: v.union(v.literal("active"), v.literal("paused"), v.literal("rejected")),
    pausedReason: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    await requireAdmin(ctx);
    await ctx.db.patch(args.videoId, {
      status: args.status,
      pausedReason: args.pausedReason,
    });
  },
});

function extractYouTubeVideoId(rawUrl: string) {
  let url: URL;
  try {
    url = new URL(rawUrl.trim());
  } catch {
    const trimmed = rawUrl.trim();
    if (/^[a-zA-Z0-9_-]{11}$/.test(trimmed)) {
      return trimmed;
    }
    return null;
  }
  const host = url.hostname.replace(/^www\./, "");
  if (host === "youtu.be") return validId(url.pathname.split("/").filter(Boolean)[0]);
  if (!host.endsWith("youtube.com")) return null;
  const parts = url.pathname.split("/").filter(Boolean);
  if (parts[0] === "shorts" && parts[1]) return validId(parts[1]);
  if (parts[0] === "embed" && parts[1]) return validId(parts[1]);
  if (parts[0] === "v" && parts[1]) return validId(parts[1]);
  return validId(url.searchParams.get("v"));
}

function validId(value: string | null | undefined) {
  return value && /^[a-zA-Z0-9_-]{11}$/.test(value) ? value : null;
}
