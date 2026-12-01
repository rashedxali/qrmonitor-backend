import { Request } from "express";
import { ipKeyGenerator, rateLimit } from "express-rate-limit";
import { Secret } from "jsonwebtoken";
import { jwtHelpers } from "@helpers/jwtHelpers";
import config from "@config/index";

const WINDOW_MS = 15 * 60 * 1000; // 15 minutes

const clientIp = (req: Request) => ipKeyGenerator(req.ip ?? "unknown");

// Only a token with a valid signature counts as a user, so forged tokens
// cannot be used to obtain fresh limits.
const userId = (req: Request): string | undefined => {
  const header = req.headers.authorization;
  if (!header?.startsWith("Bearer ")) return undefined;
  try {
    return jwtHelpers.verifyToken(
      header.slice("Bearer ".length),
      config.jwt.access_secret as Secret
    ).id;
  } catch {
    return undefined;
  }
};

const email = (req: Request) => {
  const value = req.body?.email;
  return typeof value === "string" ? value.trim().toLowerCase().slice(0, 254) : undefined;
};

const tooMany = {
  success: false,
  message: "Too many requests, please try again after 15 minutes",
};

// The frontend calls the API from its own servers, so many users can share one
// IP. Signed-in users are limited individually; anonymous traffic per IP.
export const globalLimiter = rateLimit({
  windowMs: WINDOW_MS,
  limit: (req) => (userId(req) ? 300 : 600),
  keyGenerator: (req) => {
    const id = userId(req);
    return id ? `user:${id}` : `ip:${clientIp(req)}`;
  },
  standardHeaders: "draft-7",
  legacyHeaders: false,
  message: tooMany,
});

// Failed logins, per email and IP
export const loginLimiter = rateLimit({
  windowMs: WINDOW_MS,
  limit: 10,
  skipSuccessfulRequests: true,
  keyGenerator: (req) => `login:${email(req) ?? ""}:${clientIp(req)}`,
  standardHeaders: "draft-7",
  legacyHeaders: false,
  message: tooMany,
});

// OTP and password reset requests, per email regardless of IP, so codes cannot
// be guessed and inboxes cannot be flooded
export const otpLimiter = rateLimit({
  windowMs: WINDOW_MS,
  limit: 10,
  keyGenerator: (req) => {
    const value = email(req);
    return value ? `otp:${value}` : `otp-ip:${clientIp(req)}`;
  },
  standardHeaders: "draft-7",
  legacyHeaders: false,
  message: tooMany,
});
