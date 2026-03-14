import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  profiles: defineTable({
    clerkUserId: v.string(),
    email: v.string(),
    displayName: v.string(),
    imageURL: v.optional(v.string()),
  }).index("by_clerk_user_id", ["clerkUserId"]),
});
