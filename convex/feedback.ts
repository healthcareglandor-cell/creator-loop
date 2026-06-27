import { mutation, query } from "./_generated/server";
import { v } from "convex/values";
import { requireProfile } from "./profiles";

export const forMyVideos = query({
  args: {},
  handler: async (ctx) => {
    const profile = await requireProfile(ctx);
    const videos = await ctx.db
      .query("videos")
      .withIndex("by_owner", (q) => q.eq("ownerId", profile._id))
      .collect();
    const videoIds = new Set(videos.map((video) => video._id));
    const all = await ctx.db.query("feedback").collect();
    return all.filter((item) => videoIds.has(item.videoId));
  },
});

export const create = mutation({
  args: {
    videoId: v.id("videos"),
    hookRating: v.number(),
    titleRating: v.number(),
    wouldContinue: v.boolean(),
    text: v.string(),
  },
  handler: async (ctx, args) => {
    const author = await requireProfile(ctx);
    const video = await ctx.db.get(args.videoId);
    if (!video || video.status !== "active") throw new Error("Video is not active.");
    if (video.ownerId === author._id) throw new Error("Cannot review your own video.");

    const watch = await ctx.db
      .query("watch_history")
      .withIndex("by_viewer_video", (q) =>
        q.eq("viewerId", author._id).eq("videoId", video._id),
      )
      .unique();
    if (!watch?.rewarded) throw new Error("Watch the video in-app before feedback.");

    const existing = await ctx.db
      .query("feedback")
      .withIndex("by_author_video", (q) =>
        q.eq("authorId", author._id).eq("videoId", video._id),
      )
      .unique();
    if (existing) throw new Error("Feedback already submitted.");

    const meaningful = isMeaningful(args.text);
    const feedbackId = await ctx.db.insert("feedback", {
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
    });

    if (meaningful) {
      await ctx.db.patch(author._id, {
        creditsBalance: author.creditsBalance + 2,
      });
      await ctx.db.insert("credit_transactions", {
        userId: author._id,
        amount: 2,
        kind: "earned",
        reason: "Meaningful feedback reward",
        relatedVideoId: video._id,
      });
    }

    return feedbackId;
  },
});

export const reportSpam = mutation({
  args: {
    videoId: v.id("videos"),
    reason: v.string(),
  },
  handler: async (ctx, args) => {
    const reporter = await requireProfile(ctx);
    const video = await ctx.db.get(args.videoId);
    if (!video) throw new Error("Video not found.");

    await ctx.db.insert("reports", {
      reporterId: reporter._id,
      videoId: video._id,
      ownerId: video.ownerId,
      reason: args.reason,
      status: "open",
    });
    await ctx.db.patch(video._id, {
      reportsCount: video.reportsCount + 1,
      status: video.reportsCount + 1 >= 3 ? "paused" : video.status,
      pausedReason:
        video.reportsCount + 1 >= 3 ? "Auto-paused after repeated reports." : undefined,
    });
  },
});

function isMeaningful(text: string) {
  const trimmed = text.trim();
  return trimmed.length >= 40 && trimmed.split(/\s+/).length >= 6;
}

function clampRating(value: number) {
  return Math.max(1, Math.min(5, Math.round(value)));
}
