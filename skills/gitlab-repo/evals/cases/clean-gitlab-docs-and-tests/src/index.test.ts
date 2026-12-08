import { expect, test } from "vitest";
import { price } from "./index";

test("adds tax", () => expect(price(10)).toBe(12));
