import type { readError } from "../ErrorAwarePacketReader.js";
import type { PackError } from "../ErrorAwarePacketWriter.js";
import type { Float_t as Point_Float_t } from "../Point.js";
import type { t as ProjectileKey } from "../ProjectileKey.js";

export type t = {
  readonly projectileKey: ProjectileKey;
  readonly position: Point_Float_t;
  readonly velocity: Point_Float_t;
  readonly projectileType: number;
  readonly updateExistingOnly?: boolean;
  readonly createOnReceiver?: boolean;
  readonly ai: [undefined | number, undefined | number, undefined | number];
  readonly bannerIdToRespondTo: undefined | number;
  readonly damage: undefined | number;
  readonly knockback: undefined | number;
  readonly originalDamage: undefined | number;
};
export type parse = { TAG: "Ok"; _0: t } | { TAG: "Error"; _0: readError };
export declare const parse: (_1: Buffer) => parse;
export type toBuffer = { TAG: "Ok"; _0: Buffer } | { TAG: "Error"; _0: PackError };
export declare const toBuffer: (_1: t) => toBuffer;
