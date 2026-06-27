import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

const status = v.union(
  v.literal("active"),
  v.literal("paused"),
  v.literal("rejected"),
);

export default defineSchema({
  profiles: defineTable({
    authSubject: v.string(),
    name: v.string(),
    niche: v.string(),
    language: v.string(),
    youtubeChannelLink: v.string(),
    creditsBalance: v.number(),
    trustScore: v.number(),
    isAdmin: v.boolean(),
    suspicious: v.boolean(),
    dailyWatchRewardCount: v.number(),
    dailySubmitCount: v.number(),
    dailyLimitDate: v.string(),
    avatarStorageId: v.optional(v.id("_storage")),
    creatorLevel: v.optional(v.number()),
    dailyStreak: v.optional(v.number()),
    lastActiveDate: v.optional(v.string()),
    isPremium: v.optional(v.boolean()),
    email: v.optional(v.string()),
    password: v.optional(v.string()),
    jobsCompleted: v.optional(v.number()),
    averageRating: v.optional(v.number()),
    onTimeDeliveryRate: v.optional(v.number()),
    revisionRate: v.optional(v.number()),
    disputeCount: v.optional(v.number()),
    portfolioCount: v.optional(v.number()),
  })
    .index("by_auth_subject", ["authSubject"])
    .index("by_suspicious", ["suspicious"])
    .index("by_email", ["email"]),

  videos: defineTable({
    ownerId: v.id("profiles"),
    videoUrl: v.string(),
    videoId: v.string(),
    title: v.string(),
    thumbnailUrl: v.optional(v.string()),
    channelName: v.optional(v.string()),
    publishedAt: v.optional(v.string()),
    niche: v.string(),
    language: v.string(),
    description: v.string(),
    feedbackGoal: v.optional(v.string()),
    status,
    requiredFeedback: v.boolean(),
    declaredDurationSeconds: v.number(),
    inAppEngagements: v.number(),
    reportsCount: v.number(),
    boostCredits: v.number(),
    pausedReason: v.optional(v.string()),
    boostTier: v.optional(v.number()),
    aiScore: v.optional(v.number()),
    engagementMode: v.optional(
      v.union(v.literal("quick"), v.literal("standard"), v.literal("deep")),
    ),
    baseRequiredSeconds: v.optional(v.number()),
    requiredWatchSeconds: v.optional(v.number()),
    targetEngagements: v.optional(v.number()),
    deliveredEngagements: v.optional(v.number()),
    campaignBudgetCredits: v.optional(v.number()),
    remainingBudgetCredits: v.optional(v.number()),
    campaignStatus: v.optional(
      v.union(
        v.literal("draft"),
        v.literal("active"),
        v.literal("paused"),
        v.literal("completed"),
      ),
    ),
    completionRate: v.optional(v.number()),
    avgSessionQualityScore: v.optional(v.number()),
    avgFeedbackQualityScore: v.optional(v.number()),
  })
    .index("by_owner", ["ownerId"])
    .index("by_owner_video", ["ownerId", "videoId"])
    .index("by_status", ["status"])
    .index("by_niche_language_status", ["niche", "language", "status"])
    .index("by_video_id", ["videoId"]),

  watch_history: defineTable({
    videoId: v.id("videos"),
    viewerId: v.id("profiles"),
    ownerId: v.id("profiles"),
    watchedSeconds: v.number(),
    requiredSeconds: v.number(),
    pageVisible: v.boolean(),
    cardFocused: v.boolean(),
    rewarded: v.boolean(),
    suspicious: v.boolean(),
    dayKey: v.string(),
    activeWatchSeconds: v.optional(v.number()),
    requiredWatchSeconds: v.optional(v.number()),
    completedAt: v.optional(v.string()),
    validationMethod: v.optional(v.string()),
    engagementMode: v.optional(v.string()),
    creditCostCharged: v.optional(v.number()),
    viewerCreditsEarned: v.optional(v.number()),
    visibleRatio: v.optional(v.number()),
    activeElapsedSeconds: v.optional(v.number()),
    playerCurrentTimeSeconds: v.optional(v.number()),
    sessionQualityScore: v.optional(v.number()),
    qualified: v.optional(v.boolean()),
    disqualificationReason: v.optional(v.string()),
  })
    .index("by_viewer_video", ["viewerId", "videoId"])
    .index("by_viewer_day", ["viewerId", "dayKey"])
    .index("by_suspicious", ["suspicious"]),

  feedback: defineTable({
    videoId: v.id("videos"),
    authorId: v.id("profiles"),
    ownerId: v.id("profiles"),
    hookRating: v.number(),
    titleRating: v.number(),
    wouldContinue: v.boolean(),
    text: v.string(),
    meaningful: v.boolean(),
    rewarded: v.boolean(),
    reportSpam: v.boolean(),
    feedbackQualityScore: v.optional(v.number()),
    specificityScore: v.optional(v.number()),
    helpfulVoteCount: v.optional(v.number()),
    bonusCreditsAwarded: v.optional(v.number()),
  })
    .index("by_video", ["videoId"])
    .index("by_author_video", ["authorId", "videoId"]),

  credit_transactions: defineTable({
    userId: v.id("profiles"),
    amount: v.number(),
    kind: v.union(v.literal("earned"), v.literal("spent"), v.literal("adjusted")),
    reason: v.string(),
    relatedVideoId: v.optional(v.id("videos")),
  }).index("by_user", ["userId"]),

  reports: defineTable({
    reporterId: v.id("profiles"),
    videoId: v.id("videos"),
    ownerId: v.id("profiles"),
    reason: v.string(),
    status: v.union(
      v.literal("open"),
      v.literal("reviewed"),
      v.literal("dismissed"),
    ),
  })
    .index("by_video", ["videoId"])
    .index("by_status", ["status"]),

  boosts: defineTable({
    userId: v.id("profiles"),
    videoId: v.id("videos"),
    creditsSpent: v.number(),
    active: v.boolean(),
  })
    .index("by_video", ["videoId"])
    .index("by_user", ["userId"]),

  hubRequests: defineTable({
    creatorId: v.id("profiles"),
    requestType: v.union(
      v.literal("thumbnail"),
      v.literal("title"),
      v.literal("hook"),
      v.literal("script"),
      v.literal("editing"),
      v.literal("collaboration"),
    ),
    linkedVideoId: v.optional(v.id("videos")),
    title: v.string(),
    description: v.string(),
    niche: v.string(),
    language: v.string(),
    budgetType: v.union(v.literal("credits"), v.literal("cash")),
    budgetAmount: v.number(),
    deadline: v.string(),
    requirements: v.string(),
    status: v.union(
      v.literal("open"),
      v.literal("in_progress"),
      v.literal("submitted"),
      v.literal("completed"),
      v.literal("cancelled"),
      v.literal("disputed"),
    ),
    acceptedApplicationId: v.optional(v.id("hubApplications")),
    helperId: v.optional(v.id("profiles")),
    escrowCredits: v.number(),
    reportsCount: v.number(),
    createdAt: v.string(),
  })
    .index("by_status", ["status"])
    .index("by_creator", ["creatorId"])
    .index("by_type_status", ["requestType", "status"]),

  hubApplications: defineTable({
    requestId: v.id("hubRequests"),
    applicantId: v.id("profiles"),
    message: v.string(),
    portfolioLinks: v.string(),
    expectedDelivery: v.string(),
    proposedBudget: v.optional(v.number()),
    status: v.union(v.literal("pending"), v.literal("accepted"), v.literal("rejected")),
    createdAt: v.string(),
  })
    .index("by_request", ["requestId"])
    .index("by_applicant", ["applicantId"]),

  hubSubmissions: defineTable({
    requestId: v.id("hubRequests"),
    helperId: v.id("profiles"),
    content: v.string(),
    notes: v.string(),
    status: v.union(v.literal("submitted"), v.literal("revision_requested"), v.literal("approved")),
    createdAt: v.string(),
  }).index("by_request", ["requestId"]),

  hubReviews: defineTable({
    requestId: v.id("hubRequests"),
    reviewerId: v.id("profiles"),
    helperId: v.id("profiles"),
    qualityRating: v.number(),
    communicationRating: v.number(),
    deliveryRating: v.number(),
    review: v.string(),
    createdAt: v.string(),
  })
    .index("by_helper", ["helperId"])
    .index("by_request", ["requestId"]),

  hubEscrowTransactions: defineTable({
    requestId: v.id("hubRequests"),
    fromUserId: v.optional(v.id("profiles")),
    toUserId: v.optional(v.id("profiles")),
    amount: v.number(),
    kind: v.union(v.literal("locked"), v.literal("released"), v.literal("refunded"), v.literal("admin_adjusted")),
    createdAt: v.string(),
  }).index("by_request", ["requestId"]),

  hubDisputes: defineTable({
    requestId: v.id("hubRequests"),
    openedById: v.id("profiles"),
    reason: v.string(),
    status: v.union(v.literal("open"), v.literal("resolved_helper"), v.literal("resolved_requester")),
    resolution: v.optional(v.string()),
    createdAt: v.string(),
  }).index("by_request", ["requestId"]),

  notifications: defineTable({
    userId: v.id("profiles"),
    type: v.string(),
    title: v.string(),
    body: v.string(),
    read: v.boolean(),
    createdAt: v.string(),
  }).index("by_user", ["userId"]),

  hubApplicationMessages: defineTable({
    applicationId: v.id("hubApplications"),
    senderId: v.id("profiles"),
    text: v.string(),
    createdAt: v.string(),
  }).index("by_application", ["applicationId"]),

  engagement_sessions: defineTable({
    userId: v.id("profiles"),
    videoId: v.id("videos"),
    watchedSeconds: v.number(),
    tabVisibilityDuration: v.number(),
    focusEventsCount: v.number(),
    sessionQualityScore: v.number(), // SQS score
    timestamp: v.string(),
    isBotFlagged: v.boolean(),
  })
    .index("by_user_video", ["userId", "videoId"])
    .index("by_bot_flagged", ["isBotFlagged"]),
});
