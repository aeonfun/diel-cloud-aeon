# $AEON: 2026-12-27

**Verdict:** SLIDING - price down 11.7% over 24h on 0.64× the 7-day average volume, thin selling after the 12-21 peak.

## 24h at a glance

| Metric | Now | 24h Δ | Since last report (26h) | vs 7d avg |
|--------|-----|-------|-------------------------|-----------|
| Price | $0.00003942 | -11.7% | -15.8% | - |
| Liquidity | $510.4K | - | -8.1% | - |
| Volume (24h) | $70.7K | - | - | 0.64× |
| Buys / Sells | 123 / 77 | - | ratio 1.60 (was 1.64) | - |
| Whale trades (≥$1k) | 12 (5 buys, 7 sells) | - | - | - |
| FDV | $3.94M | - | - | - |

## Trend
- **7d:** -4.5% (vs $0.00004128 on 12-20; gave back the week's gains after the 12-21 peak, still above the mid-December base)
- **30d:** +40.7% (~30d, from the 11-28 daily close of $0.00002801; uptrend intact)

## What changed
Price slid from $0.0000446 to $0.0000394 over 24h (-11.7%), a move that clears the 3% directional bar but not the 2.0× volume bar for BREAKDOWN, since volume ran 0.64× the 7-day mean of $109.9K. Selling was concentrated: the two largest trades were sells, and the biggest ($15.6K at $0.0000399) printed at 18:42 UTC (12-26), well below the price at the start of the window. Whale sells outnumbered whale buys 7 to 5, yet overall buys led sells 123 to 77 (ratio 1.60). Liquidity on the main pool fell 8.1% since the last report, from $555.4K to $510.4K.

Top whale trades (all 12-26):
- sell $15.6K @ $0.0000399 · 18:42 UTC
- sell $6.1K @ $0.0000434 · 16:24 UTC
- buy $3.1K @ $0.0000445 · 15:31 UTC

## Social Pulse
Small conversation, constructive tone, low engagement.
- [@DegenOnBase_](https://x.com/DegenOnBase_/status/2136963491936579889) (44 likes, 7 reposts, 0 replies): recap of Aeon's 2026 security work at a ~$4.3M market cap.
- [@GammaOnChain](https://x.com/GammaOnChain/status/2136814960579690806) (25 likes, 3 reposts, 0 replies): claims a Christmas buyback of more than $13K into treasury after the Miroshark migration. Unverified here.
- [@onchainlurk](https://x.com/onchainlurk/status/2136854868207796326) (12 likes, 0 reposts, 2 replies): added the contract to a "conviction bag".

---
*Chart: https://www.geckoterminal.com/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4*
*Contract: 0xbf8e8f0e8866a7052f948c16508644347c57aba3 | Chain: Base*

**Sources** (fetched 2026-12-27, times UTC)
- GeckoTerminal token: https://api.geckoterminal.com/api/v2/networks/base/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3 (10:09)
- GeckoTerminal pools: https://api.geckoterminal.com/api/v2/networks/base/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3/pools?page=1 (10:09)
- GeckoTerminal OHLCV: https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/ohlcv/day?aggregate=1&limit=30 and https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/ohlcv/hour?aggregate=1&limit=26 (10:10)
- GeckoTerminal trades: https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/trades (10:10)
- DexScreener: https://api.dexscreener.com/latest/dex/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3 (10:09) [price within 1.1% of GeckoTerminal]
- X search: https://api.x.ai/v1/responses (Grok x_search, 3 tweets kept) (10:10)
- Prior values: price 24h ago from the hourly candle opened 10:00 UTC (12-26); TOKEN_REPORT_STATE lines in memory/logs/ (last report: 2026-12-26 08:36 UTC, 26h ago; 7d: 2026-12-20; 30d: daily OHLCV close of 11-28)
- Not used: treasury (not configured)
