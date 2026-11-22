# Avatar Moments, Skins, and Reward Coins — Design

- Date: 2026-11-22
- Status: approved direction, Release A starts next
- Apps: child app, parent app, admin webapp, backend

## Locked decisions

1. **Reward Coins are a separate balance.** Existing quest coins remain “Coins”. The
   new currency is “Reward Coins” with its own ledger. Children never see a rupee
   value; only admins see the ₹ equivalent.
2. **Skins are full plush variants**, not single outfits: a skin bundles palette,
   body tone, default outfit, and optional aura. They render through `PlushLook`
   with skin overrides and appear in a new “Skins” studio tab.
3. **Account level means the child’s existing level.** Premium skins gate on it.
4. **Redemption is parent-approved, then admin-fulfilled.** Stock is reserved when
   the parent approves, not when the child taps redeem.
5. **Real-world images are admin uploads** (one image per reward, with a neutral
   placeholder fallback). No bundled product photography in the app.

## Release A — Avatar moments

- Full-screen `AvatarMoment` overlay after:
  - quest completion (child dashboard + task journey),
  - game win, loss, or draw (chess first, then the other games).
- Win / complete: avatar in `joy` + `celebrate`, points earned, confetti.
- Loss / draw: avatar in `sad` or `thinking`, encouraging copy, retry action.
- One shared widget so every game and quest uses the same moment; dismiss returns
  to the existing screen.
- No backend change; uses the response payload already returned by completion.

## Release B — Skins

- `AvatarSkin`: id, name, tier (common/premium/legendary), pricePoints,
  minLevel, palette, default outfit, aura.
- Studio gains a Skins tab; owned skins apply as a set, individual items still
  override on top.
- Premium skins require the child’s level; locked skins show the level and price.
- Backend: skin catalog + ownership in the avatar inventory; admin CRUD.

## Release C — Reward Coins and real goodies

- Wallet gains `rewardCoins` and a `rewardCoinLedger`.
- Admin-controlled settings: `pointsPerRewardCoin` (default 25),
  `coinsPerRupee` (default 10). ₹ conversion is admin-only.
- Child “Reward Shop”: real items (PS5, etc.) priced in Reward Coins, with image,
  stock, and description. No ₹ shown.
- Redemption creates a request in `pending_parent`; parent approval moves it to
  `pending_fulfilment` and reserves stock; admin marks `fulfilled` or `rejected`
  (stock released on rejection).
- Admin: rewards CRUD with image upload, stock, coin price, fulfilment queue, and
  conversion settings.

## Data model sketch

```
Wallet: coins, rewardCoins
RewardCoinLedger: childId, delta, reason, balanceAfter, createdAt
AvatarSkin: id, name, tier, pricePoints, minLevel, palette, outfit, aura
SkinOwnership: childId, skinId, acquiredAt
RewardItem: id, name, imageUrl, description, coinPrice, stock, active
RewardRedemption: id, childId, itemId, coinCost, status, parentId, adminId
PlatformSettings: pointsPerRewardCoin, coinsPerRupee
```

## Rollout

- A: child `1.3.0`
- B: child `1.4.0` + backend skins + admin skins
- C: child `1.5.0` + backend wallet/rewards + parent approvals + admin fulfilment

## Non-goals

- No real payments, shipping integrations, or rupee payouts in these releases.
- No AI companion behaviour changes; skins are visual only.
