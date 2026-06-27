import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const current = query({
  args: {},
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();
    if (!identity) return null;
    return await ctx.db
      .query("profiles")
      .withIndex("by_auth_subject", (q) => q.eq("authSubject", identity.subject))
      .unique();
  },
});

export const upsert = mutation({
  args: {
    name: v.string(),
    niche: v.string(),
    language: v.string(),
    youtubeChannelLink: v.string(),
  },
  handler: async (ctx, args) => {
    const identity = await requireIdentity(ctx);
    const existing = await ctx.db
      .query("profiles")
      .withIndex("by_auth_subject", (q) => q.eq("authSubject", identity.subject))
      .unique();

    if (existing) {
      await ctx.db.patch(existing._id, args);
      return existing._id;
    }

    return await ctx.db.insert("profiles", {
      authSubject: identity.subject,
      ...args,
      creditsBalance: 0,
      trustScore: 80,
      isAdmin: false,
      suspicious: false,
      dailyWatchRewardCount: 0,
      dailySubmitCount: 0,
      dailyLimitDate: todayKey(),
    });
  },
});

export async function requireProfile(ctx: any) {
  const identity = await requireIdentity(ctx);
  const profile = await ctx.db
    .query("profiles")
    .withIndex("by_auth_subject", (q: any) => q.eq("authSubject", identity.subject))
    .unique();
  if (!profile) throw new Error("Complete onboarding first.");
  return profile;
}

export async function requireAdmin(ctx: any) {
  const profile = await requireProfile(ctx);
  if (!profile.isAdmin) throw new Error("Admin access required.");
  return profile;
}

async function requireIdentity(ctx: any) {
  const identity = await ctx.auth.getUserIdentity();
  if (!identity) throw new Error("Authentication required.");
  return identity;
}

export function todayKey() {
  return new Date().toISOString().slice(0, 10);
}

export async function refreshDailyLimits(ctx: any, profile: any) {
  const key = todayKey();
  if (profile.dailyLimitDate === key) return profile;
  await ctx.db.patch(profile._id, {
    dailyLimitDate: key,
    dailyWatchRewardCount: 0,
    dailySubmitCount: 0,
  });
  return { ...profile, dailyLimitDate: key, dailyWatchRewardCount: 0, dailySubmitCount: 0 };
}
