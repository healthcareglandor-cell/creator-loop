import { mutation, query } from "./_generated/server";
import { v } from "convex/values";
import { requireAdmin } from "./profiles";

export const reportedVideos = query({
  args: {},
  handler: async (ctx) => {
    await requireAdmin(ctx);
    const reports = await ctx.db
      .query("reports")
      .withIndex("by_status", (q) => q.eq("status", "open"))
      .collect();
    const videos = await Promise.all(reports.map((report) => ctx.db.get(report.videoId)));
    return reports.map((report, index) => ({ report, video: videos[index] }));
  },
});

export const suspiciousUsers = query({
  args: {},
  handler: async (ctx) => {
    await requireAdmin(ctx);
    return await ctx.db
      .query("profiles")
      .withIndex("by_suspicious", (q) => q.eq("suspicious", true))
      .collect();
  },
});

export const setSuspicious = mutation({
  args: {
    profileId: v.id("profiles"),
    suspicious: v.boolean(),
  },
  handler: async (ctx, args) => {
    await requireAdmin(ctx);
    await ctx.db.patch(args.profileId, { suspicious: args.suspicious });
  },
});
