import { v } from "convex/values";

import { mutation, query } from "./_generated/server";

export const getViewerProfile = query({
  args: {},
  returns: v.object({
    clerkUserId: v.string(),
    email: v.string(),
    displayName: v.string(),
    imageURL: v.optional(v.string()),
    hasProfile: v.boolean(),
  }),
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();

    if (identity === null) {
      return {
        clerkUserId: "unauthenticated",
        email: "unauthenticated",
        displayName: "Unauthenticated",
        hasProfile: false,
      };
    }

    const email = getPrimaryEmail(identity);
    const displayName = getDisplayName(identity, email);
    const imageURL = getImageURL(identity);

    const profile = await ctx.db
      .query("profiles")
      .withIndex("by_clerk_user_id", (q) =>
        q.eq("clerkUserId", identity.subject),
      )
      .unique();

    return {
      clerkUserId: identity.subject,
      email,
      displayName,
      imageURL,
      hasProfile: profile !== null,
    };
  },
});

export const syncCurrentUser = mutation({
  args: {},
  returns: v.string(),
  handler: async (ctx) => {
    const identity = await ctx.auth.getUserIdentity();

    if (identity === null) {
      throw new Error("Unauthenticated call to syncCurrentUser");
    }

    const email = getPrimaryEmail(identity);
    const displayName = getDisplayName(identity, email);
    const imageURL = getImageURL(identity);

    const existingProfile = await ctx.db
      .query("profiles")
      .withIndex("by_clerk_user_id", (q) =>
        q.eq("clerkUserId", identity.subject),
      )
      .unique();

    if (existingProfile) {
      await ctx.db.patch(existingProfile._id, {
        email,
        displayName,
        imageURL,
      });

      return "Convex profile updated from Clerk.";
    }

    await ctx.db.insert("profiles", {
      clerkUserId: identity.subject,
      email,
      displayName,
      imageURL,
    });

    return "Convex profile created from Clerk.";
  },
});

function getPrimaryEmail(identity: {
  email?: string;
  emailAddress?: string;
  [key: string]: unknown;
}) {
  const email = identity.email ?? identity.emailAddress;
  return typeof email === "string" && email.length > 0
    ? email
    : "unknown@example.com";
}

function getDisplayName(
  identity: {
    name?: string;
    given_name?: string;
    family_name?: string;
  },
  fallbackEmail: string,
) {
  if (identity.name) {
    return identity.name;
  }

  const nameParts = [identity.given_name, identity.family_name].filter(Boolean);
  if (nameParts.length > 0) {
    return nameParts.join(" ");
  }

  return fallbackEmail;
}

function getImageURL(identity: {
  image_url?: string;
  picture?: string;
}) {
  const imageURL = identity.image_url ?? identity.picture;
  return typeof imageURL === "string" && imageURL.length > 0
    ? imageURL
    : undefined;
}
