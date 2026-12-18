const { initializeTestApp } = require("firebase-functions-test");
const { expect } = require("chai");
const { rateLimit } = require("./rate_limiter");

// Mock Firebase Admin
jest.mock("firebase-admin", () => {
  const mockFirestore = {
    collection: jest.fn(),
    runTransaction: jest.fn(),
  };
  return {
    getFirestore: jest.fn(() => mockFirestore),
    initializeApp: jest.fn(),
  };
});

describe("Rate Limiter", () => {
  let mockFirestore;
  let db;
  let docRef;

  beforeEach(() => {
    jest.clearAllMocks();

    mockFirestore = {
      collection: jest.fn(),
      runTransaction: jest.fn(),
    };

    // Mock getFirestore to return our mock
    admin.getFirestore = jest.fn(() => mockFirestore);

    db = mockFirestore;
    docRef = jest.fn(() => "test-doc");
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it("should allow first request in sliding window", async () => {
    docRef = jest.fn(() => "test-doc");

    const result = await rateLimit({
      key: "user_test",
      windowMs: 60000, // 1 minute
      maxRequests: 5,
    });

    expect(result.allowed).to.be.true;
    expect(result.remaining).to.be.least(4);
    expect(result.message).to.be.null;
  });

  it("should deny when at limit", async () => {
    // Simulate 5 requests already made
    docRef = jest.fn(() => "test-doc");
    const docData = {
      timestamps: [Date.now() - 5000, Date.now() - 4000, Date.now() - 3000, Date.now() - 2000, Date.now() - 1000], // 5 timestamps
      updatedAt: new Date(),
    };

    const result = await rateLimit({
      key: "user_test",
      windowMs: 60000,
      maxRequests: 5,
    });

    expect(result.allowed).to.be.false;
    expect(result.remaining).to.be.equal(0);
    expect(result.retryAfter).to.be.above(0);
  });

  it("should work with token bucket algorithm", async () => {
    docRef = jest.fn(() => "test-doc");
    const docData = {
      tokens: 3, // 3 tokens available
      lastRefill: Date.now(),
      updatedAt: new Date(),
    };

    // First call: should allow 1 request
    const result1 = await rateLimit({
      key: "user_test",
      windowMs: 60000,
      maxRequests: 5,
      burstCapacity: 5,
      algorithm: "token-bucket",
    });

    expect(result1.allowed).to.be.true;
    expect(result1.remaining).to.be.equal(2); // 3-1 = 2

    // Second call: should still allow
    const result2 = await rateLimit({
      key: "user_test",
      windowMs: 60000,
      maxRequests: 5,
      burstCapacity: 5,
      algorithm: "token-bucket",
    });

    expect(result2.allowed).to.be.true;
    expect(result2.remaining).to.be.equal(1); // 2-1 = 1

    // Third call: should exceed limit
    const result3 = await rateLimit({
      key: "user_test",
      windowMs: 60000,
      maxRequests: 5,
      burstCapacity: 5,
      algorithm: "token-bucket",
    });

    expect(result3.allowed).to.be.false;
    expect(result3.remaining).to.be.equal(0);
  });
});