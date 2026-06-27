import { action, internalMutation, mutation, query } from "./_generated/server";
import { v } from "convex/values";
import { internal } from "./_generated/api";

const demoPeers = [
  {
    authSubject: "demo|arjun",
    email: "arjun@loop.com",
    password: "123",
    name: "Arjun Frames",
    niche: "Filmmaking",
    language: "English",
    youtubeChannelLink: "https://youtube.com/@arjunframes",
    creditsBalance: 7,
    trustScore: 84,
    suspicious: false,
  },
  {
    authSubject: "demo|nila",
    email: "nila@loop.com",
    password: "123",
    name: "Nila Eats",
    niche: "Food",
    language: "Tamil",
    youtubeChannelLink: "https://youtube.com/@nilaeats",
    creditsBalance: 21,
    trustScore: 76,
    suspicious: true,
  },
];

export const bootstrap = mutation({
  args: {
    authSubject: v.string(),
    name: v.optional(v.string()),
    niche: v.optional(v.string()),
    language: v.optional(v.string()),
    youtubeChannelLink: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const isMaya = args.authSubject === "demo|maya";
    const profile = await upsertProfile(ctx, {
      authSubject: args.authSubject,
      name: args.name ?? "Maya Rivers",
      niche: args.niche ?? "Creator Education",
      language: args.language ?? "English",
      youtubeChannelLink:
        args.youtubeChannelLink ?? "https://youtube.com/@mayarivers",
      creditsBalance: 14,
      trustScore: 92,
      suspicious: false,
      isAdmin: true,
      email: isMaya ? "maya@loop.com" : (args.authSubject.startsWith("email|") ? args.authSubject.split("|")[1] : undefined),
      password: isMaya ? "123" : undefined,
    });

    await seedDemoContent(ctx);
    return await stateFor(ctx, profile.authSubject);
  },
});

export const getState = query({
  args: { authSubject: v.string() },
  handler: async (ctx, args) => {
    return await stateFor(ctx, args.authSubject);
  },
});

export const registerUser = mutation({
  args: {
    email: v.string(),
    password: v.string(),
    name: v.string(),
    niche: v.string(),
    language: v.string(),
    youtubeChannelLink: v.string(),
  },
  handler: async (ctx, args) => {
    const emailNormalized = args.email.trim().toLowerCase();
    const existing = await ctx.db
      .query("profiles")
      .withIndex("by_email", (q) => q.eq("email", emailNormalized))
      .unique();
    if (existing) {
      throw new Error("Email already in use");
    }

    const authSubject = `email|${emailNormalized}`;

    const profile = await upsertProfile(ctx, {
      authSubject,
      email: emailNormalized,
      password: args.password,
      name: args.name,
      niche: args.niche,
      language: args.language,
      youtubeChannelLink: args.youtubeChannelLink,
      creditsBalance: 10, // Starting balance is 10 Credits!
      trustScore: 80,
      suspicious: false,
      isAdmin: false,
    });

    await seedDemoContent(ctx);
    return await stateFor(ctx, profile.authSubject);
  },
});

export const loginUser = mutation({
  args: {
    email: v.string(),
    password: v.string(),
  },
  handler: async (ctx, args) => {
    const emailNormalized = args.email.trim().toLowerCase();
    const profile = await ctx.db
      .query("profiles")
      .withIndex("by_email", (q) => q.eq("email", emailNormalized))
      .unique();
    
    if (!profile) {
      throw new Error("User not found");
    }

    if (profile.password !== args.password) {
      throw new Error("Invalid password");
    }

    await seedDemoContent(ctx);
    return await stateFor(ctx, profile.authSubject);
  },
});

export const resetWatchHistory = mutation({
  args: { authSubject: v.string() },
  handler: async (ctx, args) => {
    const profile = await ctx.db
      .query("profiles")
      .withIndex("by_auth_subject", (q) => q.eq("authSubject", args.authSubject))
      .unique();
    if (!profile) throw new Error("Profile not found");

    const history = await ctx.db
      .query("watch_history")
      .filter((q) => q.eq(q.field("viewerId"), profile._id))
      .collect();
    for (const record of history) {
      await ctx.db.delete(record._id);
    }

    await ctx.db.patch(profile._id, {
      dailyWatchRewardCount: 0,
      creditsBalance: 10,
    });

    return await stateFor(ctx, args.authSubject);
  },
});

export const submitVideoFromUrl = action({
  args: {
    authSubject: v.string(),
    videoUrl: v.string(),
    niche: v.string(),
    language: v.string(),
    feedbackGoal: v.string(),
    requiredFeedback: v.boolean(),
    engagementMode: v.optional(
      v.union(v.literal("quick"), v.literal("standard"), v.literal("deep")),
    ),
    targetEngagements: v.optional(v.number()),
  },
  handler: async (ctx, args): Promise<any> => {
    const videoId = extractYouTubeVideoId(args.videoUrl);
    if (!videoId) throw new Error("Enter a valid YouTube link.");

    const apiKey = process.env.YOUTUBE_API_KEY;
    const metadata = await fetchYouTubeMetadata(videoId, apiKey);
    await ctx.runMutation(internal.app.createVideoFromMetadata, {
      authSubject: args.authSubject,
      videoUrl: args.videoUrl,
      videoId,
      niche: args.niche,
      language: args.language,
      feedbackGoal: args.feedbackGoal,
      requiredFeedback: args.requiredFeedback,
      engagementMode: args.engagementMode ?? "quick",
      targetEngagements: args.targetEngagements ?? 10,
      ...metadata,
    });
    return await ctx.runQuery(internal.app.getStateInternal, {
      authSubject: args.authSubject,
    });
  },
});

export const getStateInternal = query({
  args: { authSubject: v.string() },
  handler: async (ctx, args) => {
    return await stateFor(ctx, args.authSubject);
  },
});

export const createVideoFromMetadata = internalMutation({
  args: {
    authSubject: v.string(),
    videoUrl: v.string(),
    videoId: v.string(),
    title: v.string(),
    thumbnailUrl: v.string(),
    durationSeconds: v.number(),
    channelName: v.string(),
    description: v.string(),
    publishedAt: v.string(),
    niche: v.string(),
    language: v.string(),
    feedbackGoal: v.string(),
    requiredFeedback: v.boolean(),
    engagementMode: v.optional(
      v.union(v.literal("quick"), v.literal("standard"), v.literal("deep")),
    ),
    targetEngagements: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const profile = await refreshDailyLimits(
      ctx,
      await profileByAuth(ctx, args.authSubject),
    );
    if (profile.dailySubmitCount >= 3) {
      throw new Error("Daily submit limit reached.");
    }
    const campaign = prepareCampaign({
      profile,
      durationSeconds: args.durationSeconds,
      mode: args.engagementMode ?? "quick",
      targetEngagements: args.targetEngagements ?? 10,
    });
    if (profile.creditsBalance < campaign.budgetCredits) {
      throw new Error(`Not enough exposure credits. This campaign costs ${campaign.budgetCredits}.`);
    }

    const duplicate = await ctx.db
      .query("videos")
      .withIndex("by_video_id", (q) => q.eq("videoId", args.videoId))
      .first();
    if (duplicate) throw new Error("This video has already been submitted by a creator.");

    const createdVideoId = await ctx.db.insert("videos", {
      ownerId: profile._id,
      videoUrl: args.videoUrl,
      videoId: args.videoId,
      title: args.title,
      thumbnailUrl: args.thumbnailUrl,
      channelName: args.channelName,
      publishedAt: args.publishedAt,
      niche: args.niche,
      language: args.language,
      description: args.description || `Creator video discovered on CreatorLoop (ID: ${args.videoId}).`,
      feedbackGoal: args.feedbackGoal,
      status: "active",
      requiredFeedback: args.requiredFeedback,
      declaredDurationSeconds: args.durationSeconds,
      inAppEngagements: 0,
      reportsCount: 0,
      boostCredits: 0,
      engagementMode: campaign.mode,
      baseRequiredSeconds: campaign.baseRequiredSeconds,
      requiredWatchSeconds: campaign.requiredSeconds,
      targetEngagements: campaign.targetEngagements,
      deliveredEngagements: 0,
      campaignBudgetCredits: campaign.budgetCredits,
      remainingBudgetCredits: campaign.budgetCredits,
      campaignStatus: "active",
      completionRate: 0,
      avgSessionQualityScore: 0,
      avgFeedbackQualityScore: 0,
    });
    await ctx.db.patch(profile._id, {
      dailySubmitCount: profile.dailySubmitCount + 1,
      creditsBalance: profile.creditsBalance - campaign.budgetCredits,
    });
    await ctx.db.insert("credit_transactions", {
      userId: profile._id,
      amount: -campaign.budgetCredits,
      kind: "spent",
      reason: `${campaign.label} campaign budget`,
      relatedVideoId: createdVideoId,
    });
  },
});

export const submitVideo = mutation({
  args: {
    authSubject: v.string(),
    videoUrl: v.string(),
    title: v.string(),
    niche: v.string(),
    language: v.string(),
    description: v.string(),
    requiredFeedback: v.boolean(),
    declaredDurationSeconds: v.number(),
    engagementMode: v.optional(
      v.union(v.literal("quick"), v.literal("standard"), v.literal("deep")),
    ),
    targetEngagements: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const profile = await refreshDailyLimits(
      ctx,
      await profileByAuth(ctx, args.authSubject),
    );
    if (profile.dailySubmitCount >= 3) {
      throw new Error("Daily submit limit reached.");
    }
    if (args.declaredDurationSeconds <= 0) {
      throw new Error("Enter a valid video duration.");
    }
    const campaign = prepareCampaign({
      profile,
      durationSeconds: args.declaredDurationSeconds,
      mode: args.engagementMode ?? "quick",
      targetEngagements: args.targetEngagements ?? 10,
    });
    if (profile.creditsBalance < campaign.budgetCredits) {
      throw new Error(`Not enough exposure credits. This campaign costs ${campaign.budgetCredits}.`);
    }

    const videoId = extractYouTubeVideoId(args.videoUrl);
    if (!videoId) throw new Error("Enter a valid YouTube link.");

    const duplicate = await ctx.db
      .query("videos")
      .withIndex("by_video_id", (q) => q.eq("videoId", videoId))
      .first();
    if (duplicate) throw new Error("This video has already been submitted by a creator.");

    const createdVideoId = await ctx.db.insert("videos", {
      ownerId: profile._id,
      videoUrl: args.videoUrl,
      videoId,
      title: args.title,
      thumbnailUrl: thumbnailUrlFor(videoId),
      channelName: "",
      publishedAt: "",
      niche: args.niche,
      language: args.language,
      description: args.description,
      feedbackGoal: args.description,
      status: "active",
      requiredFeedback: args.requiredFeedback,
      declaredDurationSeconds: args.declaredDurationSeconds,
      inAppEngagements: 0,
      reportsCount: 0,
      boostCredits: 0,
      engagementMode: campaign.mode,
      baseRequiredSeconds: campaign.baseRequiredSeconds,
      requiredWatchSeconds: campaign.requiredSeconds,
      targetEngagements: campaign.targetEngagements,
      deliveredEngagements: 0,
      campaignBudgetCredits: campaign.budgetCredits,
      remainingBudgetCredits: campaign.budgetCredits,
      campaignStatus: "active",
      completionRate: 0,
      avgSessionQualityScore: 0,
      avgFeedbackQualityScore: 0,
    });
    await ctx.db.patch(profile._id, {
      dailySubmitCount: profile.dailySubmitCount + 1,
      creditsBalance: profile.creditsBalance - campaign.budgetCredits,
    });
    await ctx.db.insert("credit_transactions", {
      userId: profile._id,
      amount: -campaign.budgetCredits,
      kind: "spent",
      reason: `${campaign.label} campaign budget`,
      relatedVideoId: createdVideoId,
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const recordInAppEngagement = mutation({
  args: {
    authSubject: v.string(),
    videoId: v.string(),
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
    const viewer = await refreshDailyLimits(
      ctx,
      await profileByAuth(ctx, args.authSubject),
    );
    const video = await ctx.db.get(args.videoId as any);
    if (!video || video.status !== "active") throw new Error("Video is not active.");
    if (video.ownerId === viewer._id) throw new Error("Own videos are excluded.");
    const mode = engagementModeFor(video);
    const requiredSeconds = video.requiredWatchSeconds ??
      requiredWatchSeconds(video.declaredDurationSeconds, mode);
    const creditCost = engagementModeCost(mode);
    const remainingBudget = video.remainingBudgetCredits ?? Math.max(25, video.boostCredits ?? 0);
    const campaignStatus = video.campaignStatus ?? "active";

    const existing = await ctx.db
      .query("watch_history")
      .withIndex("by_viewer_video", (q) =>
        q.eq("viewerId", viewer._id).eq("videoId", video._id),
      )
      .unique();
    if (existing?.rewarded) return await stateFor(ctx, args.authSubject);

    const activeSeconds = args.activeWatchSeconds ?? args.watchedSeconds;

    // Server-side Anti-Cheat Velocity Check (completing too many videos too fast)
    const today = todayKey();
    const recentHistory = await ctx.db
      .query("watch_history")
      .withIndex("by_viewer_day", (q) => q.eq("viewerId", viewer._id).eq("dayKey", today))
      .collect();
    const now = Date.now();
    const extremelyFastCompletions = recentHistory.filter(h => {
      const completedTime = h.completedAt ? new Date(h.completedAt).getTime() : now;
      return now - completedTime < 30000; // completed in the last 30 seconds
    });
    const tooFast = extremelyFastCompletions.length >= 3;

    const hasCampaignBudget = campaignStatus === "active" && remainingBudget >= creditCost;
    const qualifies =
      args.pageVisible &&
      args.cardFocused &&
      activeSeconds >= requiredSeconds &&
      viewer.dailyWatchRewardCount < 20 &&
      !tooFast &&
      hasCampaignBudget;

    // 1. Calculate Session Quality Score (SQS) out of 100
    const visibilityRatio = args.pageVisible ? 1.0 : 0.0;
    const focusRatio = args.cardFocused ? 1.0 : 0.0;
    const watchCompletion = Math.min(1.0, activeSeconds / requiredSeconds);
    const sessionQualityScore = Math.round(watchCompletion * 60 + visibilityRatio * 20 + focusRatio * 20);
    const isBotFlagged = sessionQualityScore < 20 || activeSeconds < 3;
    const viewerCreditsEarned = qualifies ? engagementModeReward(mode) : 0;
    const disqualificationReason = qualifies
      ? undefined
      : !hasCampaignBudget
        ? "Campaign budget exhausted."
        : tooFast
          ? "Too many completions too quickly."
          : activeSeconds < requiredSeconds
            ? "Required in-app watch time was not reached."
            : "Session was not active and visible.";

    // 2. Insert into the engagement_sessions table for advanced analytics
    await ctx.db.insert("engagement_sessions", {
      userId: viewer._id,
      videoId: video._id,
      watchedSeconds: activeSeconds,
      tabVisibilityDuration: args.pageVisible ? activeSeconds : 0,
      focusEventsCount: args.cardFocused ? 1 : 0,
      sessionQualityScore,
      timestamp: new Date().toISOString(),
      isBotFlagged: isBotFlagged || tooFast,
    });

    // 3. Streak Calculations
    const lastActive = viewer.lastActiveDate ?? today;
    let newStreak = viewer.dailyStreak ?? 0;
    if (lastActive !== today) {
      const yesterday = new Date();
      yesterday.setDate(yesterday.getDate() - 1);
      const yesterdayStr = yesterday.toISOString().slice(0, 10);
      if (lastActive === yesterdayStr) {
        newStreak += 1;
      } else {
        newStreak = 1; // reset streak if missed
      }
    } else if (newStreak === 0) {
      newStreak = 1; // first active day
    }

    // 4. Calculate Levels (XP directly maps to credits and streaks)
    const currentCredits = viewer.creditsBalance + viewerCreditsEarned;
    const calculatedLevel = Math.min(10, Math.floor(currentCredits / 10) + 1);
    const newLevel = Math.max(viewer.creatorLevel ?? 1, calculatedLevel);

    const suspicious = isBotFlagged || !args.pageVisible || !args.cardFocused || activeSeconds < 5 || tooFast;

    if (tooFast) {
      await ctx.db.patch(viewer._id, { suspicious: true });
    }

    await ctx.db.insert("watch_history", {
      videoId: video._id,
      viewerId: viewer._id,
      ownerId: video.ownerId,
      watchedSeconds: activeSeconds,
      requiredSeconds,
      pageVisible: args.pageVisible,
      cardFocused: args.cardFocused,
      rewarded: qualifies,
      suspicious: suspicious,
      dayKey: today,
      activeWatchSeconds: activeSeconds,
      requiredWatchSeconds: requiredSeconds,
      completedAt: args.completedAt ?? new Date().toISOString(),
      validationMethod: args.validationMethod ?? "active_engagement",
      engagementMode: mode,
      creditCostCharged: qualifies ? creditCost : 0,
      viewerCreditsEarned,
      visibleRatio: visibilityRatio,
      activeElapsedSeconds: activeSeconds,
      playerCurrentTimeSeconds: args.watchedSeconds,
      sessionQualityScore,
      qualified: qualifies,
      disqualificationReason,
    });

    if (qualifies) {
      await ctx.db.patch(viewer._id, {
        creditsBalance: viewer.creditsBalance + viewerCreditsEarned,
        dailyWatchRewardCount: viewer.dailyWatchRewardCount + 1,
        dailyStreak: newStreak,
        lastActiveDate: today,
        creatorLevel: newLevel,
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
        avgSessionQualityScore: Math.round(
          (((video.avgSessionQualityScore ?? sessionQualityScore) * Math.max(0, delivered - 1)) +
            sessionQualityScore) /
            delivered,
        ),
      });
      await ctx.db.insert("credit_transactions", {
        userId: viewer._id,
        amount: viewerCreditsEarned,
        kind: "earned",
        reason: `${engagementModeLabel(mode)} in-app engagement`,
        relatedVideoId: video._id,
      });
    } else {
      await ctx.db.patch(viewer._id, {
        dailyStreak: newStreak,
        lastActiveDate: today,
      });
    }

    return await stateFor(ctx, args.authSubject);
  },
});

export const createFeedback = mutation({
  args: {
    authSubject: v.string(),
    videoId: v.string(),
    hookRating: v.number(),
    titleRating: v.number(),
    wouldContinue: v.boolean(),
    text: v.string(),
  },
  handler: async (ctx, args) => {
    const author = await profileByAuth(ctx, args.authSubject);
    const video = await ctx.db.get(args.videoId as any);
    if (!video || video.status !== "active") throw new Error("Video is not active.");
    if (video.ownerId === author._id) throw new Error("Cannot review your own video.");

    const existing = await ctx.db
      .query("feedback")
      .withIndex("by_author_video", (q) =>
        q.eq("authorId", author._id).eq("videoId", video._id),
      )
      .unique();
    if (existing) throw new Error("Feedback already submitted.");

    const feedbackQualityScore = feedbackQuality(args.text, args.hookRating, args.titleRating);
    const meaningful = feedbackQualityScore >= 65;
    const bonusCredits = feedbackQualityScore >= 85 ? 2 : meaningful ? 1 : 0;
    await ctx.db.insert("feedback", {
      videoId: video._id,
      authorId: author._id,
      ownerId: video.ownerId,
      hookRating: clampRating(args.hookRating),
      titleRating: clampRating(args.titleRating),
      wouldContinue: args.wouldContinue,
      text: args.text.trim(),
      meaningful,
      rewarded: meaningful,
      reportSpam: false,
      feedbackQualityScore,
      specificityScore: specificityScore(args.text),
      helpfulVoteCount: 0,
      bonusCreditsAwarded: bonusCredits,
    });

    if (meaningful) {
      await ctx.db.patch(author._id, {
        creditsBalance: author.creditsBalance + bonusCredits,
      });
      await ctx.db.insert("credit_transactions", {
        userId: author._id,
        amount: bonusCredits,
        kind: "earned",
        reason: bonusCredits > 1 ? "High-quality feedback reward" : "Meaningful feedback reward",
        relatedVideoId: video._id,
      });
    }

    return await stateFor(ctx, args.authSubject);
  },
});

export const reportVideo = mutation({
  args: {
    authSubject: v.string(),
    videoId: v.string(),
    reason: v.string(),
  },
  handler: async (ctx, args) => {
    const reporter = await profileByAuth(ctx, args.authSubject);
    const video = await ctx.db.get(args.videoId as any);
    if (!video) throw new Error("Video not found.");
    if (video.ownerId === reporter._id) throw new Error("Cannot report your own video.");

    await ctx.db.insert("reports", {
      reporterId: reporter._id,
      videoId: video._id,
      ownerId: video.ownerId,
      reason: args.reason,
      status: "open",
    });
    const reportsCount = video.reportsCount + 1;
    await ctx.db.patch(video._id, {
      reportsCount,
      status: reportsCount >= 3 ? "paused" : video.status,
      pausedReason:
        reportsCount >= 3 ? "Auto-paused after repeated reports." : undefined,
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const boostVideo = mutation({
  args: {
    authSubject: v.string(),
    videoId: v.string(),
    credits: v.number(),
  },
  handler: async (ctx, args) => {
    const profile = await profileByAuth(ctx, args.authSubject);
    const video = await ctx.db.get(args.videoId as any);
    if (!video || video.ownerId !== profile._id) {
      throw new Error("Only the owner can boost this video.");
    }
    const credits = Math.max(1, Math.floor(args.credits));
    if (profile.creditsBalance < credits) throw new Error("Not enough exposure credits.");

    await ctx.db.patch(profile._id, {
      creditsBalance: profile.creditsBalance - credits,
    });
    await ctx.db.patch(video._id, {
      boostCredits: video.boostCredits + credits,
      remainingBudgetCredits: (video.remainingBudgetCredits ?? Math.max(25, video.boostCredits ?? 0)) + credits,
      campaignBudgetCredits: (video.campaignBudgetCredits ?? Math.max(25, video.boostCredits ?? 0)) + credits,
      campaignStatus: "active",
    });
    await ctx.db.insert("boosts", {
      userId: profile._id,
      videoId: video._id,
      creditsSpent: credits,
      active: true,
    });
    await ctx.db.insert("credit_transactions", {
      userId: profile._id,
      amount: -credits,
      kind: "spent",
      reason: "Boost inside CreatorLoop",
      relatedVideoId: video._id,
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const moderateVideo = mutation({
  args: {
    authSubject: v.string(),
    videoId: v.string(),
    status: v.union(v.literal("active"), v.literal("paused"), v.literal("rejected")),
  },
  handler: async (ctx, args) => {
    const admin = await profileByAuth(ctx, args.authSubject);
    if (!admin.isAdmin) throw new Error("Admin access required.");
    await ctx.db.patch(args.videoId as any, { status: args.status });
    return await stateFor(ctx, args.authSubject);
  },
});

export const createHubRequest = mutation({
  args: {
    authSubject: v.string(),
    requestType: v.union(
      v.literal("thumbnail"),
      v.literal("title"),
      v.literal("hook"),
      v.literal("script"),
      v.literal("editing"),
      v.literal("collaboration"),
    ),
    linkedVideoId: v.optional(v.string()),
    title: v.string(),
    description: v.string(),
    niche: v.string(),
    language: v.string(),
    budgetType: v.union(v.literal("credits"), v.literal("cash")),
    budgetAmount: v.number(),
    deadline: v.string(),
    requirements: v.string(),
  },
  handler: async (ctx, args) => {
    const profile = await profileByAuth(ctx, args.authSubject);
    const budget = Math.max(1, Math.floor(args.budgetAmount));
    if (args.budgetType === "credits" && profile.creditsBalance < budget) {
      throw new Error("Not enough credits for escrow.");
    }
    if (budget >= 50 && profile.trustScore < 70) {
      throw new Error("High-budget jobs require trust score 70+.");
    }

    // Daily limit check: max 3 requests per day
    const today = new Date().toISOString().slice(0, 10);
    const allRequests = await ctx.db.query("hubRequests").collect();
    const countToday = allRequests.filter(
      (r) => r.creatorId === profile._id && r.createdAt.startsWith(today)
    ).length;
    if (countToday >= 3) {
      throw new Error("Daily Creator Hub request limit reached.");
    }

    const requestId = await ctx.db.insert("hubRequests", {
      creatorId: profile._id,
      requestType: args.requestType,
      linkedVideoId: args.linkedVideoId ? (args.linkedVideoId as any) : undefined,
      title: args.title.trim(),
      description: args.description.trim(),
      niche: args.niche,
      language: args.language,
      budgetType: args.budgetType,
      budgetAmount: budget,
      deadline: args.deadline,
      requirements: args.requirements.trim(),
      status: "open",
      escrowCredits: args.budgetType === "credits" ? budget : 0,
      reportsCount: 0,
      createdAt: new Date().toISOString(),
    });
    if (args.budgetType === "credits") {
      await ctx.db.patch(profile._id, { creditsBalance: profile.creditsBalance - budget });
      await ctx.db.insert("hubEscrowTransactions", {
        requestId,
        fromUserId: profile._id,
        amount: budget,
        kind: "locked",
        createdAt: new Date().toISOString(),
      });
      await ctx.db.insert("credit_transactions", {
        userId: profile._id,
        amount: -budget,
        kind: "spent",
        reason: "Creator Hub escrow locked",
      });
    }
    return await stateFor(ctx, args.authSubject);
  },
});

export const applyToHubRequest = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    message: v.string(),
    portfolioLinks: v.string(),
    expectedDelivery: v.string(),
    proposedBudget: v.optional(v.number()),
  },
  handler: async (ctx, args) => {
    const applicant = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || request.status !== "open") throw new Error("Request is not open.");
    if (request.creatorId === applicant._id) throw new Error("You cannot apply to your own request.");
    const applicationId = await ctx.db.insert("hubApplications", {
      requestId: request._id,
      applicantId: applicant._id,
      message: args.message.trim(),
      portfolioLinks: args.portfolioLinks.trim(),
      expectedDelivery: args.expectedDelivery.trim(),
      proposedBudget: args.proposedBudget,
      status: "pending",
      createdAt: new Date().toISOString(),
    });
    await ctx.db.insert("notifications", {
      userId: request.creatorId,
      type: "new_application",
      title: "New application received",
      body: `${applicant.name} applied to ${request.title}.`,
      read: false,
      createdAt: new Date().toISOString(),
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const acceptHubApplication = mutation({
  args: { authSubject: v.string(), requestId: v.string(), applicationId: v.string() },
  handler: async (ctx, args) => {
    const owner = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    const application = await ctx.db.get(args.applicationId as any);
    if (!request || request.creatorId !== owner._id) throw new Error("Only owner can accept.");
    if (!application || application.requestId !== request._id) throw new Error("Application not found.");
    await ctx.db.patch(request._id, {
      status: "in_progress",
      acceptedApplicationId: application._id,
      helperId: application.applicantId,
    });
    await ctx.db.patch(application._id, { status: "accepted" });
    await ctx.db.insert("notifications", {
      userId: application.applicantId,
      type: "application_accepted",
      title: "Application accepted",
      body: `Your application for ${request.title} was accepted.`,
      read: false,
      createdAt: new Date().toISOString(),
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const submitHubWork = mutation({
  args: { authSubject: v.string(), requestId: v.string(), content: v.string(), notes: v.string() },
  handler: async (ctx, args) => {
    const helper = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || request.helperId !== helper._id) throw new Error("Only accepted helper can submit.");
    await ctx.db.insert("hubSubmissions", {
      requestId: request._id,
      helperId: helper._id,
      content: args.content.trim(),
      notes: args.notes.trim(),
      status: "submitted",
      createdAt: new Date().toISOString(),
    });
    await ctx.db.patch(request._id, { status: "submitted" });
    await ctx.db.insert("notifications", {
      userId: request.creatorId,
      type: "work_submitted",
      title: "Work submitted",
      body: `${helper.name} submitted work for ${request.title}.`,
      read: false,
      createdAt: new Date().toISOString(),
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const completeHubRequest = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    qualityRating: v.number(),
    communicationRating: v.number(),
    deliveryRating: v.number(),
    review: v.string(),
  },
  handler: async (ctx, args) => {
    const owner = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || request.creatorId !== owner._id || !request.helperId) {
      throw new Error("Only owner can complete this request.");
    }
    const helper = await ctx.db.get(request.helperId);
    if (request.budgetType === "credits" && helper && request.escrowCredits > 0) {
      await ctx.db.patch(helper._id, {
        creditsBalance: helper.creditsBalance + request.escrowCredits,
      });
      await ctx.db.insert("hubEscrowTransactions", {
        requestId: request._id,
        toUserId: helper._id,
        amount: request.escrowCredits,
        kind: "released",
        createdAt: new Date().toISOString(),
      });
    }
    await ctx.db.patch(request._id, { status: "completed", escrowCredits: 0 });
    await ctx.db.insert("hubReviews", {
      requestId: request._id,
      reviewerId: owner._id,
      helperId: request.helperId,
      qualityRating: clampRating(args.qualityRating),
      communicationRating: clampRating(args.communicationRating),
      deliveryRating: clampRating(args.deliveryRating),
      review: args.review.trim(),
      createdAt: new Date().toISOString(),
    });
    await recalculateHelperReputation(ctx, request.helperId);
    return await stateFor(ctx, args.authSubject);
  },
});

export const rejectHubApplication = mutation({
  args: {
    authSubject: v.string(),
    applicationId: v.string(),
  },
  handler: async (ctx, args) => {
    const profile = await profileByAuth(ctx, args.authSubject);
    const application = await ctx.db.get(args.applicationId as any);
    if (!application) throw new Error("Application not found.");
    const request = await ctx.db.get(application.requestId);
    if (!request || request.creatorId !== profile._id) {
      throw new Error("Only the request owner can reject applications.");
    }
    await ctx.db.patch(application._id, { status: "rejected" });
    
    await ctx.db.insert("notifications", {
      userId: application.applicantId,
      type: "application_rejected",
      title: "Application rejected",
      body: `Your application for "${request.title}" was rejected.`,
      read: false,
      createdAt: new Date().toISOString(),
    });
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const sendApplicationMessage = mutation({
  args: {
    authSubject: v.string(),
    applicationId: v.string(),
    text: v.string(),
  },
  handler: async (ctx, args) => {
    const profile = await profileByAuth(ctx, args.authSubject);
    const application = await ctx.db.get(args.applicationId as any);
    if (!application) throw new Error("Application not found.");
    const request = await ctx.db.get(application.requestId);
    if (!request) throw new Error("Request not found.");
    
    if (profile._id !== application.applicantId && profile._id !== request.creatorId) {
      throw new Error("You are not authorized to message on this application.");
    }
    
    await ctx.db.insert("hubApplicationMessages", {
      applicationId: application._id,
      senderId: profile._id,
      text: args.text.trim(),
      createdAt: new Date().toISOString(),
    });
    
    const recipientId = profile._id === request.creatorId ? application.applicantId : request.creatorId;
    await ctx.db.insert("notifications", {
      userId: recipientId,
      type: "new_application_message",
      title: "New application message",
      body: `${profile.name} sent a message: ${args.text.slice(0, 40)}...`,
      read: false,
      createdAt: new Date().toISOString(),
    });
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const requestHubRevision = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    feedback: v.string(),
  },
  handler: async (ctx, args) => {
    const owner = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || request.creatorId !== owner._id) {
      throw new Error("Only the owner can request revisions.");
    }
    if (request.status !== "submitted") {
      throw new Error("Can only request revisions for submitted work.");
    }
    
    await ctx.db.patch(request._id, { status: "in_progress" });
    
    const submissions = await ctx.db
      .query("hubSubmissions")
      .withIndex("by_request", (q: any) => q.eq("requestId", request._id))
      .collect();
    const lastSubmission = submissions[submissions.length - 1];
    if (lastSubmission) {
      await ctx.db.patch(lastSubmission._id, { status: "revision_requested" });
    }
    
    if (request.helperId) {
      await ctx.db.insert("notifications", {
        userId: request.helperId,
        type: "revision_requested",
        title: "Revision requested",
        body: `Revision requested on "${request.title}": ${args.feedback}`,
        read: false,
        createdAt: new Date().toISOString(),
      });
    }
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const rejectHubSubmission = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    reason: v.string(),
  },
  handler: async (ctx, args) => {
    const owner = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || request.creatorId !== owner._id) {
      throw new Error("Only the owner can reject submissions.");
    }
    if (request.status !== "submitted") {
      throw new Error("Can only reject submitted work.");
    }
    
    if (request.helperId) {
      await ctx.db.insert("notifications", {
        userId: request.helperId,
        type: "work_rejected",
        title: "Submission rejected",
        body: `Your submission for "${request.title}" was rejected: ${args.reason}`,
        read: false,
        createdAt: new Date().toISOString(),
      });
    }
    
    await ctx.db.patch(request._id, {
      status: "open",
      acceptedApplicationId: undefined,
      helperId: undefined,
    });
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const openHubDispute = mutation({
  args: { authSubject: v.string(), requestId: v.string(), reason: v.string() },
  handler: async (ctx, args) => {
    const user = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request || (request.creatorId !== user._id && request.helperId !== user._id)) {
      throw new Error("Only involved creators can dispute this request.");
    }
    await ctx.db.patch(request._id, { status: "disputed" });
    await ctx.db.insert("hubDisputes", {
      requestId: request._id,
      openedById: user._id,
      reason: args.reason.trim(),
      status: "open",
      createdAt: new Date().toISOString(),
    });
    return await stateFor(ctx, args.authSubject);
  },
});

export const resolveHubDispute = mutation({
  args: {
    authSubject: v.string(),
    disputeId: v.string(),
    resolution: v.union(v.literal("helper"), v.literal("requester")),
    note: v.string(),
  },
  handler: async (ctx, args) => {
    const admin = await profileByAuth(ctx, args.authSubject);
    if (!admin.isAdmin) throw new Error("Admin access required.");
    
    const dispute = await ctx.db.get(args.disputeId as any);
    if (!dispute || dispute.status !== "open") throw new Error("Dispute not found or already resolved.");
    
    const request = await ctx.db.get(dispute.requestId);
    if (!request) throw new Error("Request not found.");
    
    const creator = await ctx.db.get(request.creatorId);
    const helper = request.helperId ? await ctx.db.get(request.helperId) : null;
    
    if (args.resolution === "helper") {
      if (request.budgetType === "credits" && request.escrowCredits > 0 && helper) {
        await ctx.db.patch(helper._id, {
          creditsBalance: helper.creditsBalance + request.escrowCredits,
        });
        await ctx.db.insert("hubEscrowTransactions", {
          requestId: request._id,
          toUserId: helper._id,
          amount: request.escrowCredits,
          kind: "released",
          createdAt: new Date().toISOString(),
        });
        await ctx.db.insert("credit_transactions", {
          userId: helper._id,
          amount: request.escrowCredits,
          kind: "earned",
          reason: `Escrow released by admin resolution for "${request.title}"`,
        });
      }
      
      await ctx.db.patch(request._id, { status: "completed", escrowCredits: 0 });
      await ctx.db.patch(dispute._id, {
        status: "resolved_helper",
        resolution: args.note,
      });
      
      await ctx.db.insert("notifications", {
        userId: request.creatorId,
        type: "dispute_resolved",
        title: "Dispute resolved",
        body: `Dispute on "${request.title}" resolved in favor of helper.`,
        read: false,
        createdAt: new Date().toISOString(),
      });
      if (helper) {
        await ctx.db.insert("notifications", {
          userId: helper._id,
          type: "dispute_resolved",
          title: "Dispute resolved",
          body: `Dispute on "${request.title}" resolved in favor of helper. Credits released.`,
          read: false,
          createdAt: new Date().toISOString(),
        });
        await recalculateHelperReputation(ctx, helper._id);
      }
    } else {
      if (request.budgetType === "credits" && request.escrowCredits > 0 && creator) {
        await ctx.db.patch(creator._id, {
          creditsBalance: creator.creditsBalance + request.escrowCredits,
        });
        await ctx.db.insert("hubEscrowTransactions", {
          requestId: request._id,
          toUserId: creator._id,
          amount: request.escrowCredits,
          kind: "refunded",
          createdAt: new Date().toISOString(),
        });
        await ctx.db.insert("credit_transactions", {
          userId: creator._id,
          amount: request.escrowCredits,
          kind: "earned",
          reason: `Escrow refunded by admin resolution for "${request.title}"`,
        });
      }
      
      await ctx.db.patch(request._id, { status: "cancelled", escrowCredits: 0 });
      await ctx.db.patch(dispute._id, {
        status: "resolved_requester",
        resolution: args.note,
      });
      
      await ctx.db.insert("notifications", {
        userId: request.creatorId,
        type: "dispute_resolved",
        title: "Dispute resolved",
        body: `Dispute on "${request.title}" resolved in favor of requester. Credits refunded.`,
        read: false,
        createdAt: new Date().toISOString(),
      });
      if (helper) {
        await ctx.db.insert("notifications", {
          userId: helper._id,
          type: "dispute_resolved",
          title: "Dispute resolved",
          body: `Dispute on "${request.title}" resolved in favor of requester.`,
          read: false,
          createdAt: new Date().toISOString(),
        });
        await recalculateHelperReputation(ctx, helper._id);
      }
    }
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const moderateHubRequest = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    action: v.union(v.literal("approve"), v.literal("block")),
  },
  handler: async (ctx, args) => {
    const admin = await profileByAuth(ctx, args.authSubject);
    if (!admin.isAdmin) throw new Error("Admin access required.");
    
    const request = await ctx.db.get(args.requestId as any);
    if (!request) throw new Error("Request not found.");
    
    if (args.action === "block") {
      const creator = await ctx.db.get(request.creatorId);
      if (request.budgetType === "credits" && request.escrowCredits > 0 && creator) {
        await ctx.db.patch(creator._id, {
          creditsBalance: creator.creditsBalance + request.escrowCredits,
        });
        await ctx.db.insert("hubEscrowTransactions", {
          requestId: request._id,
          toUserId: creator._id,
          amount: request.escrowCredits,
          kind: "refunded",
          createdAt: new Date().toISOString(),
        });
        await ctx.db.insert("credit_transactions", {
          userId: creator._id,
          amount: request.escrowCredits,
          kind: "earned",
          reason: `Escrow refunded due to blocked request "${request.title}"`,
        });
      }
      await ctx.db.patch(request._id, { status: "cancelled", escrowCredits: 0 });
    } else {
      await ctx.db.patch(request._id, { reportsCount: 0 });
    }
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const reportHubRequest = mutation({
  args: {
    authSubject: v.string(),
    requestId: v.string(),
    reason: v.string(),
  },
  handler: async (ctx, args) => {
    const profile = await profileByAuth(ctx, args.authSubject);
    const request = await ctx.db.get(args.requestId as any);
    if (!request) throw new Error("Request not found.");
    if (request.creatorId === profile._id) throw new Error("Cannot report your own request.");
    
    const reportsCount = (request.reportsCount ?? 0) + 1;
    await ctx.db.patch(request._id, { reportsCount });
    
    if (reportsCount >= 3) {
      await ctx.db.patch(request._id, { status: "cancelled" });
      const creator = await ctx.db.get(request.creatorId);
      if (request.budgetType === "credits" && request.escrowCredits > 0 && creator) {
        await ctx.db.patch(creator._id, {
          creditsBalance: creator.creditsBalance + request.escrowCredits,
        });
        await ctx.db.insert("hubEscrowTransactions", {
          requestId: request._id,
          toUserId: creator._id,
          amount: request.escrowCredits,
          kind: "refunded",
          createdAt: new Date().toISOString(),
        });
        await ctx.db.patch(request._id, { escrowCredits: 0 });
      }
    }
    
    return await stateFor(ctx, args.authSubject);
  },
});

export const reportProfile = mutation({
  args: {
    authSubject: v.string(),
    userId: v.string(),
    reason: v.string(),
  },
  handler: async (ctx, args) => {
    const reporter = await profileByAuth(ctx, args.authSubject);
    if (reporter._id === args.userId) throw new Error("Cannot report yourself.");
    
    await ctx.db.patch(args.userId as any, { suspicious: true });
    
    return await stateFor(ctx, args.authSubject);
  },
});

async function recalculateHelperReputation(ctx: any, helperId: any) {
  const completedJobs = await ctx.db
    .query("hubRequests")
    .withIndex("by_status", (q: any) => q.eq("status", "completed"))
    .collect();
  const helperJobs = completedJobs.filter((r: any) => r.helperId === helperId);
  const jobsCompletedCount = helperJobs.length;

  const reviews = await ctx.db
    .query("hubReviews")
    .withIndex("by_helper", (q: any) => q.eq("helperId", helperId))
    .collect();
  
  let averageRating = 5.0;
  if (reviews.length > 0) {
    const totalRatingSum = reviews.reduce((sum: number, r: any) => {
      const avg = (r.qualityRating + r.communicationRating + r.deliveryRating) / 3;
      return sum + avg;
    }, 0);
    averageRating = totalRatingSum / reviews.length;
  }

  let onTimeCount = 0;
  for (const job of helperJobs) {
    const submissions = await ctx.db
      .query("hubSubmissions")
      .withIndex("by_request", (q: any) => q.eq("requestId", job._id))
      .collect();
    const firstSubmission = submissions[0];
    if (firstSubmission) {
      if (new Date(firstSubmission.createdAt) <= new Date(job.deadline)) {
        onTimeCount++;
      }
    } else {
      onTimeCount++;
    }
  }
  const onTimeDeliveryRate = helperJobs.length > 0 ? onTimeCount / helperJobs.length : 1.0;

  let jobsWithRevisions = 0;
  for (const job of helperJobs) {
    const submissions = await ctx.db
      .query("hubSubmissions")
      .withIndex("by_request", (q: any) => q.eq("requestId", job._id))
      .collect();
    const hasRevision = submissions.some((s: any) => s.status === "revision_requested");
    if (hasRevision) {
      jobsWithRevisions++;
    }
  }
  const revisionRate = helperJobs.length > 0 ? jobsWithRevisions / helperJobs.length : 0.0;

  const allDisputes = await ctx.db.query("hubDisputes").collect();
  const helperDisputes = allDisputes.filter((d: any) => {
    return helperJobs.some((job: any) => job._id === d.requestId);
  });
  const disputeCount = helperDisputes.length;

  const allApps = await ctx.db
    .query("hubApplications")
    .withIndex("by_applicant", (q: any) => q.eq("applicantId", helperId))
    .collect();
  const acceptedApps = allApps.filter((a: any) => a.status === "accepted");
  const portfolioCount = acceptedApps.filter((a: any) => a.portfolioLinks && a.portfolioLinks.trim().length > 0).length;

  await ctx.db.patch(helperId, {
    jobsCompleted: jobsCompletedCount,
    averageRating: Math.round(averageRating * 10) / 10,
    onTimeDeliveryRate: Math.round(onTimeDeliveryRate * 100) / 100,
    revisionRate: Math.round(revisionRate * 100) / 100,
    disputeCount,
    portfolioCount,
  });
}

async function stateFor(ctx: any, authSubject: string) {
  const currentUser = await ctx.db
    .query("profiles")
    .withIndex("by_auth_subject", (q: any) => q.eq("authSubject", authSubject))
    .unique();

  const rawProfiles = await ctx.db.query("profiles").collect();
  const profiles = rawProfiles.map((p: any) => ({
    ...p,
    creatorLevel: p.creatorLevel ?? 1,
    dailyStreak: p.dailyStreak ?? 0,
    lastActiveDate: p.lastActiveDate ?? todayKey(),
    isPremium: p.isPremium ?? false,
  }));

  const rawVideos = await ctx.db.query("videos").collect();
  const videos = rawVideos.map((v: any) => ({
    ...v,
    boostTier: v.boostTier ?? 0,
    aiScore: v.aiScore ?? 75,
    engagementMode: engagementModeFor(v),
    baseRequiredSeconds: v.baseRequiredSeconds ?? baseRequiredWatchSeconds(v.declaredDurationSeconds),
    requiredWatchSeconds: v.requiredWatchSeconds ??
      requiredWatchSeconds(v.declaredDurationSeconds, engagementModeFor(v)),
    targetEngagements: v.targetEngagements ?? Math.max(25, v.inAppEngagements ?? 0),
    deliveredEngagements: v.deliveredEngagements ?? v.inAppEngagements ?? 0,
    campaignBudgetCredits: v.campaignBudgetCredits ?? Math.max(25, v.boostCredits ?? 0),
    remainingBudgetCredits: v.remainingBudgetCredits ?? Math.max(25, v.boostCredits ?? 0),
    campaignStatus: v.campaignStatus ?? "active",
    completionRate: v.completionRate ?? 0,
    avgSessionQualityScore: v.avgSessionQualityScore ?? 0,
    avgFeedbackQualityScore: v.avgFeedbackQualityScore ?? 0,
  }));

  const feedback = await ctx.db.query("feedback").collect();
  const watchHistory = currentUser
    ? (await ctx.db.query("watch_history").collect()).filter(
        (watch: any) => watch.viewerId === currentUser._id,
      )
    : [];
  const transactions = currentUser
    ? await ctx.db
        .query("credit_transactions")
        .withIndex("by_user", (q: any) => q.eq("userId", currentUser._id))
        .collect()
    : [];
  const hubRequests = await ctx.db.query("hubRequests").collect();
  const hubApplications = await ctx.db.query("hubApplications").collect();
  const hubSubmissions = await ctx.db.query("hubSubmissions").collect();
  const hubReviews = await ctx.db.query("hubReviews").collect();
  const hubDisputes = await ctx.db.query("hubDisputes").collect();
  const hubApplicationMessages = await ctx.db.query("hubApplicationMessages").collect();
  const notifications = currentUser
    ? await ctx.db
        .query("notifications")
        .withIndex("by_user", (q: any) => q.eq("userId", currentUser._id))
        .collect()
    : [];

  return {
    currentUserId: currentUser?._id ?? null,
    profiles,
    videos,
    watchHistory,
    feedback,
    creditTransactions: transactions,
    hubRequests,
    hubApplications,
    hubSubmissions,
    hubReviews,
    hubDisputes,
    hubApplicationMessages,
    notifications,
  };
}

async function seedDemoContent(ctx: any) {
  for (const peer of demoPeers) {
    await upsertProfile(ctx, { ...peer, isAdmin: false });
  }

  const videos = await ctx.db.query("videos").collect();
  if (videos.length > 0) {
    await repairDemoVideos(ctx);
    return;
  }

  const arjun = await profileByAuth(ctx, "demo|arjun");
  const nila = await profileByAuth(ctx, "demo|nila");

  await ctx.db.insert("videos", {
    ownerId: arjun._id,
    videoUrl: "https://www.youtube.com/watch?v=_0nDNM0ZZag",
    videoId: "_0nDNM0ZZag",
    title: "PEDDI: Massa Massa (Full Audio): Ram Charan | Janhvi Kapoor | A R Rahman",
    thumbnailUrl: thumbnailUrlFor("_0nDNM0ZZag"),
    channelName: "T-Series",
    publishedAt: "2026-05-01T00:00:00Z",
    niche: "Creator Education",
    language: "English",
    description: "Creator video discovered on CreatorLoop.",
    feedbackGoal: "Opening hook and pacing for music discovery",
    status: "active",
    requiredFeedback: true,
    declaredDurationSeconds: 223,
    inAppEngagements: 18,
    reportsCount: 0,
    boostCredits: 3,
    engagementMode: "standard",
    baseRequiredSeconds: baseRequiredWatchSeconds(223),
    requiredWatchSeconds: requiredWatchSeconds(223, "standard"),
    targetEngagements: 50,
    deliveredEngagements: 18,
    campaignBudgetCredits: 100,
    remainingBudgetCredits: 64,
    campaignStatus: "active",
    completionRate: 18 / 50,
    avgSessionQualityScore: 82,
    avgFeedbackQualityScore: 0,
  });

  await ctx.db.insert("videos", {
    ownerId: nila._id,
    videoUrl: "https://youtube.com/shorts/aqz-KE-bpKQ",
    videoId: "aqz-KE-bpKQ",
    title: "Street food plating in 20 seconds",
    thumbnailUrl: thumbnailUrlFor("aqz-KE-bpKQ"),
    channelName: "CreatorLoop demo",
    publishedAt: "2026-05-01T00:00:00Z",
    niche: "Food",
    language: "Tamil",
    description: "Does the title match the payoff?",
    feedbackGoal: "Title and payoff match",
    status: "active",
    requiredFeedback: false,
    declaredDurationSeconds: 25,
    inAppEngagements: 31,
    reportsCount: 2,
    boostCredits: 0,
    engagementMode: "quick",
    baseRequiredSeconds: baseRequiredWatchSeconds(25),
    requiredWatchSeconds: requiredWatchSeconds(25, "quick"),
    targetEngagements: 50,
    deliveredEngagements: 31,
    campaignBudgetCredits: 50,
    remainingBudgetCredits: 19,
    campaignStatus: "active",
    completionRate: 31 / 50,
    avgSessionQualityScore: 76,
    avgFeedbackQualityScore: 0,
  });

  const requests = await ctx.db.query("hubRequests").collect();
  if (requests.length === 0) {
    const arjun = await profileByAuth(ctx, "demo|arjun");
    const nila = await profileByAuth(ctx, "demo|nila");
    const maya = await profileByAuth(ctx, "demo|maya");

    // 1. Arjun's thumbnail request (Open)
    await ctx.db.insert("hubRequests", {
      creatorId: arjun._id,
      requestType: "thumbnail",
      title: "Need stronger thumbnail for music discovery",
      description: "Looking for two bold thumbnail directions with readable text and a clearer focal point.",
      niche: "Creator Education",
      language: "English",
      budgetType: "credits",
      budgetAmount: 6,
      deadline: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString(),
      requirements: "Submit image URL and notes explaining the visual hook.",
      status: "open",
      escrowCredits: 6,
      reportsCount: 0,
      createdAt: new Date(Date.now() - 5 * 60 * 60 * 1000).toISOString(),
    });

    // 2. Nila's title request (Open)
    await ctx.db.insert("hubRequests", {
      creatorId: nila._id,
      requestType: "title",
      title: "Rewrite title for Tamil food short",
      description: "Need 3-5 title options that make the payoff clearer.",
      niche: "Food",
      language: "Tamil",
      budgetType: "credits",
      budgetAmount: 4,
      deadline: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000).toISOString(),
      requirements: "Keep titles short and mobile-readable.",
      status: "open",
      escrowCredits: 4,
      reportsCount: 0,
      createdAt: new Date(Date.now() - 12 * 60 * 60 * 1000).toISOString(),
    });

    // 3. Arjun's cash collab request (Open)
    await ctx.db.insert("hubRequests", {
      creatorId: arjun._id,
      requestType: "collaboration",
      title: "Collab with creator education channel",
      description: "Looking for an English-speaking creator to co-create a feedback sprint video.",
      niche: "Creator Education",
      language: "English",
      budgetType: "cash",
      budgetAmount: 2500,
      deadline: new Date(Date.now() + 10 * 24 * 60 * 60 * 1000).toISOString(),
      requirements: "Share channel link, audience fit, and 2 collaboration ideas.",
      status: "open",
      escrowCredits: 0,
      reportsCount: 0,
      createdAt: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString(),
    });

    // Seed completed job + review so reputation metrics are filled for nila
    const hrCompleted = await ctx.db.insert("hubRequests", {
      creatorId: maya._id,
      requestType: "hook",
      title: "Need hook ideas for editing channel",
      description: "Need feedback on the first 5 seconds of my next editing tutorial.",
      niche: "Filmmaking",
      language: "English",
      budgetType: "credits",
      budgetAmount: 5,
      deadline: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000).toISOString(),
      requirements: "Provide 3 alternative opening lines.",
      status: "completed",
      helperId: nila._id,
      escrowCredits: 0,
      reportsCount: 0,
      createdAt: new Date(Date.now() - 5 * 24 * 60 * 60 * 1000).toISOString(),
    });

    await ctx.db.insert("hubApplications", {
      requestId: hrCompleted,
      applicantId: nila._id,
      message: "I can write highly engaging hooks for editing videos.",
      portfolioLinks: "nilaeats.com/portfolio",
      expectedDelivery: "2 days",
      proposedBudget: 5,
      status: "accepted",
      createdAt: new Date(Date.now() - 4 * 24 * 60 * 60 * 1000).toISOString(),
    });

    await ctx.db.insert("hubSubmissions", {
      requestId: hrCompleted,
      helperId: nila._id,
      content: "1. Stop editing like it's 2015. Here's why. 2. The 3 editing tricks that keeping viewers glued...",
      notes: "Here are the hook options.",
      status: "approved",
      createdAt: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000).toISOString(),
    });

    await ctx.db.insert("hubReviews", {
      requestId: hrCompleted,
      reviewerId: maya._id,
      helperId: nila._id,
      qualityRating: 5,
      communicationRating: 5,
      deliveryRating: 5,
      review: "Excellent hook options, very creative and on time!",
      createdAt: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
    });

    await recalculateHelperReputation(ctx, nila._id);
    await recalculateHelperReputation(ctx, arjun._id);
    await recalculateHelperReputation(ctx, maya._id);
  }
}

async function repairDemoVideos(ctx: any) {
  const badDemo = await ctx.db
    .query("videos")
    .withIndex("by_video_id", (q: any) => q.eq("videoId", "dQw4w9WgXcQ"))
    .first();
  if (!badDemo) return;
  await ctx.db.patch(badDemo._id, {
    videoUrl: "https://www.youtube.com/watch?v=_0nDNM0ZZag",
    videoId: "_0nDNM0ZZag",
    title: "PEDDI: Massa Massa (Full Audio): Ram Charan | Janhvi Kapoor | A R Rahman",
    thumbnailUrl: thumbnailUrlFor("_0nDNM0ZZag"),
    channelName: "T-Series",
    publishedAt: "2026-05-01T00:00:00Z",
    niche: "Creator Education",
    language: "English",
    description: "Creator video discovered on CreatorLoop.",
    feedbackGoal: "Opening hook and pacing for music discovery",
    declaredDurationSeconds: 223,
    baseRequiredSeconds: baseRequiredWatchSeconds(223),
    requiredWatchSeconds: requiredWatchSeconds(223, "standard"),
  });
}

async function upsertProfile(ctx: any, args: any) {
  const existing = await ctx.db
    .query("profiles")
    .withIndex("by_auth_subject", (q: any) => q.eq("authSubject", args.authSubject))
    .unique();

  if (existing) {
    await ctx.db.patch(existing._id, {
      name: args.name,
      niche: args.niche,
      language: args.language,
      youtubeChannelLink: args.youtubeChannelLink,
      isAdmin: args.isAdmin ?? existing.isAdmin,
      suspicious: args.suspicious ?? existing.suspicious,
      email: args.email !== undefined ? args.email : existing.email,
      password: args.password !== undefined ? args.password : existing.password,
    });
    return await ctx.db.get(existing._id);
  }

  const id = await ctx.db.insert("profiles", {
    authSubject: args.authSubject,
    name: args.name,
    niche: args.niche,
    language: args.language,
    youtubeChannelLink: args.youtubeChannelLink,
    creditsBalance: args.creditsBalance ?? 0,
    trustScore: args.trustScore ?? 80,
    isAdmin: args.isAdmin ?? false,
    suspicious: args.suspicious ?? false,
    dailyWatchRewardCount: 0,
    dailySubmitCount: 0,
    dailyLimitDate: todayKey(),
    creatorLevel: args.creatorLevel ?? 1,
    dailyStreak: args.dailyStreak ?? 0,
    lastActiveDate: args.lastActiveDate ?? todayKey(),
    isPremium: args.isPremium ?? false,
    email: args.email,
    password: args.password,
  });
  return await ctx.db.get(id);
}

async function profileByAuth(ctx: any, authSubject: string) {
  const profile = await ctx.db
    .query("profiles")
    .withIndex("by_auth_subject", (q: any) => q.eq("authSubject", authSubject))
    .unique();
  if (!profile) throw new Error("Complete onboarding first.");
  return profile;
}

async function refreshDailyLimits(ctx: any, profile: any) {
  const day = todayKey();
  if (profile.dailyLimitDate === day) return profile;
  await ctx.db.patch(profile._id, {
    dailyLimitDate: day,
    dailyWatchRewardCount: 0,
    dailySubmitCount: 0,
  });
  return {
    ...profile,
    dailyLimitDate: day,
    dailyWatchRewardCount: 0,
    dailySubmitCount: 0,
  };
}

function todayKey() {
  return new Date().toISOString().slice(0, 10);
}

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

async function fetchYouTubeMetadata(videoId: string, apiKey: string | undefined) {
  if (apiKey) {
    try {
      const url = new URL("https://www.googleapis.com/youtube/v3/videos");
      url.searchParams.set("part", "snippet,contentDetails");
      url.searchParams.set("id", videoId);
      url.searchParams.set("key", apiKey);

      const response = await fetch(url.toString());
      if (response.ok) {
        const data = await response.json();
        const item = data.items?.[0];
        if (item) {
          const snippet = item.snippet ?? {};
          const duration = parseIsoDuration(item.contentDetails?.duration ?? "");
          return {
            title: String(snippet.title ?? "Untitled YouTube video"),
            thumbnailUrl:
              snippet.thumbnails?.maxres?.url ??
              snippet.thumbnails?.standard?.url ??
              snippet.thumbnails?.high?.url ??
              snippet.thumbnails?.medium?.url ??
              snippet.thumbnails?.default?.url ??
              thumbnailUrlFor(videoId),
            durationSeconds: duration > 0 ? duration : 180,
            channelName: String(snippet.channelTitle ?? "YouTube Creator"),
            description: String(snippet.description ?? ""),
            publishedAt: String(snippet.publishedAt ?? new Date().toISOString()),
          };
        }
      }
    } catch (e) {
      console.warn("YouTube API call failed, trying oEmbed fallback:", e);
    }
  }

  // Fallback 1: YouTube oEmbed API
  try {
    const oembedUrl = `https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=${videoId}&format=json`;
    const response = await fetch(oembedUrl);
    if (response.ok) {
      const data = await response.json();
      return {
        title: String(data.title ?? `YouTube Video ${videoId}`),
        thumbnailUrl: String(data.thumbnail_url ?? thumbnailUrlFor(videoId)),
        durationSeconds: 120, // reasonable default duration for fallbacks
        channelName: String(data.author_name ?? "YouTube Creator"),
        description: `Creator video discovered on CreatorLoop (ID: ${videoId}).`,
        publishedAt: new Date().toISOString(),
      };
    }
  } catch (e) {
    console.warn("YouTube oEmbed call failed, trying mock fallback:", e);
  }

  // Fallback 2: Premium Mock Data
  return {
    title: `Creator Loop Video (${videoId})`,
    thumbnailUrl: thumbnailUrlFor(videoId),
    durationSeconds: 150,
    channelName: "Independent Creator",
    description: `A fantastic video submitted by an independent creator (Video ID: ${videoId}).`,
    publishedAt: new Date().toISOString(),
  };
}

function parseIsoDuration(value: string) {
  const match = value.match(
    /^P(?:(\d+)D)?T?(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?$/,
  );
  if (!match) return 0;
  const days = Number(match[1] ?? 0);
  const hours = Number(match[2] ?? 0);
  const minutes = Number(match[3] ?? 0);
  const seconds = Number(match[4] ?? 0);
  return days * 86400 + hours * 3600 + minutes * 60 + seconds;
}

function thumbnailUrlFor(videoId: string) {
  return `https://i.ytimg.com/vi/${videoId}/hqdefault.jpg`;
}

function isMeaningful(text: string) {
  const trimmed = text.trim();
  return trimmed.length >= 40 && trimmed.split(/\s+/).length >= 6;
}

function specificityScore(text: string) {
  const trimmed = text.trim();
  const words = trimmed.split(/\s+/).filter(Boolean).length;
  const hasConcreteCue = /(hook|title|thumbnail|pace|intro|audio|edit|story|retention|first|because|suggest|try)/i.test(trimmed);
  return Math.min(100, words * 5 + (hasConcreteCue ? 25 : 0));
}

function feedbackQuality(text: string, hookRating: number, titleRating: number) {
  const trimmed = text.trim();
  const lengthScore = Math.min(100, trimmed.length / 1.2);
  const specific = specificityScore(trimmed);
  const ratingsUseful = hookRating !== titleRating ? 100 : 70;
  return Math.round(lengthScore * 0.35 + specific * 0.45 + ratingsUseful * 0.20);
}

function clampRating(value: number) {
  return Math.max(1, Math.min(5, Math.round(value)));
}

type EngagementMode = "quick" | "standard" | "deep";

function engagementModeFor(video: any): EngagementMode {
  return video.engagementMode === "deep" || video.engagementMode === "standard"
    ? video.engagementMode
    : "quick";
}

function engagementModeCost(mode: EngagementMode) {
  if (mode === "deep") return 4;
  if (mode === "standard") return 2;
  return 1;
}

function engagementModeReward(mode: EngagementMode) {
  return mode === "deep" ? 2 : 1;
}

function engagementModeLabel(mode: EngagementMode) {
  if (mode === "deep") return "Deep Engagement";
  if (mode === "standard") return "Standard Exposure";
  return "Quick Exposure";
}

function engagementTargetCap(profile: any) {
  if ((profile.trustScore ?? 80) >= 90) return 250;
  if ((profile.trustScore ?? 80) >= 70) return 100;
  return 25;
}

function prepareCampaign(args: {
  profile: any;
  durationSeconds: number;
  mode: EngagementMode;
  targetEngagements: number;
}) {
  const targetCap = engagementTargetCap(args.profile);
  const targetEngagements = Math.max(
    1,
    Math.min(targetCap, 500, Math.floor(args.targetEngagements)),
  );
  const baseRequiredSeconds = baseRequiredWatchSeconds(args.durationSeconds);
  const requiredSeconds = requiredWatchSeconds(args.durationSeconds, args.mode);
  const budgetCredits = targetEngagements * engagementModeCost(args.mode);
  return {
    mode: args.mode,
    label: engagementModeLabel(args.mode),
    targetEngagements,
    baseRequiredSeconds,
    requiredSeconds,
    budgetCredits,
  };
}

function baseRequiredWatchSeconds(durationSeconds: number) {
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
  const required = Math.ceil(duration * percentage);
  return Math.min(Math.ceil(duration * 0.9), Math.max(minSeconds, Math.min(required, maxSeconds)));
}

function requiredWatchSeconds(durationSeconds: number, mode: EngagementMode = "standard") {
  const base = baseRequiredWatchSeconds(durationSeconds);
  const multiplier = mode === "deep" ? 1.4 : mode === "quick" ? 0.75 : 1;
  const cap = mode === "deep" ? 360 : mode === "standard" ? 240 : 120;
  return Math.min(cap, Math.ceil(base * multiplier));
}
