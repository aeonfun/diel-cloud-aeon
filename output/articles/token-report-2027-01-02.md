# $AEON: 2027-01-02

**Verdict:** SLIDING - -17.0% over 24h on 0.84x volume, thin selling; price is back to $0.0000364.

## 24h at a glance

| Metric | Now | 24h Δ | Since last report (27h) | vs 7d avg |
|--------|-----|-------|-------------------------|-----------|
| Price | $0.0000364 | -17.0% | -12.1% | - |
| Liquidity | $483.9K | - | -8.8% | - |
| Volume (24h) | $63.1K | - | - | 0.84× |
| Buys / Sells | 107 / 43 | - | ratio 2.49 (was 1.07) | - |
| Whale trades (≥$1k) | 10 (4 buys / 6 sells) | - | - | - |
| FDV | $3.64M | - | - | - |

## Trend
- **7d:** -22.3% vs the 12-26 report price of $0.00004679 (rolling over: 24.6% fall from the 12-29 close of $0.0000482 to today)
- **30d:** +82.7% from the 12-04 close (~30d, daily candles); up overall, after a 29.7% fall from 12-20 to 01-02. High close $0.0000518 on 12-20, low close $0.0000192 on 12-05.

## What changed
The hourly candles put price at $0.0000438 a day ago and $0.0000364 now, a -17.0% move that clears the 10% line but not the 2.0x volume bar (0.84x the 7d average of $75.1K), so it reads as SLIDING rather than BREAKDOWN. Main-pool liquidity dropped 8.8% since the last report, from $530.3K to $483.9K on the aeon / WETH pool. Buyers outnumbered sellers 107 to 43 by count, yet price fell: the tape shows 6 whale sells against 4 whale buys. Largest whale trades:
- sell $17.1K @ $0.0000410 · 15:50 UTC (01-01)
- sell $2.1K @ $0.0000374 · 05:17 UTC
- buy $2.0K @ $0.0000397 · 15:50 UTC (01-01)

One $17.1K sell on 01-01 accounts for more than a quarter of the day's volume.

## Social Pulse
Small, mostly positive chatter that did not move price: a couple of low-engagement posts framing AEON as an AI-on-Base project.
- x.com/AIonBase_ (11 likes, 1 repost, 3 replies): lists $aeon among trending AI-on-Base projects this week. https://x.com/AIonBase_/status/2139222152335462700
- x.com/billyjhaay (22 likes, 0 reposts, 2 replies): calls the AEON contract a "Base gem" for Q1 2027. https://x.com/billyjhaay/status/2139011152457953395
- x.com/CryptoJeff96 (10 likes, 0 reposts, 0 replies): cites GitHub bug-fix proof tied to @aeonframework as a bullish signal. https://x.com/CryptoJeff96/status/2138999913807798573

---
*Chart: https://www.geckoterminal.com/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4*
*Contract: 0xbf8e8f0e8866a7052f948c16508644347c57aba3 | Chain: Base*

**Sources** (fetched 2027-01-02, times UTC)
- GeckoTerminal token: https://api.geckoterminal.com/api/v2/networks/base/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3 (10:15)
- GeckoTerminal pools: https://api.geckoterminal.com/api/v2/networks/base/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3/pools?page=1 (10:15)
- GeckoTerminal OHLCV: https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/ohlcv/day?aggregate=1&limit=30 and https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/ohlcv/hour?aggregate=1&limit=26 (10:15)
- GeckoTerminal trades: https://api.geckoterminal.com/api/v2/networks/base/pools/0x4a9b9e13975d26f4e3e17c655593bb82145dd4452aedafb826d856b817c9cfd4/trades (10:15)
- DexScreener: https://api.dexscreener.com/latest/dex/tokens/0xbf8e8f0e8866a7052f948c16508644347c57aba3 (10:15) [price within 1.0% of GeckoTerminal]
- X search: https://api.x.ai/v1/responses (Grok x_search, 3 tweets kept) (10:15)
- Prior values: price 24h ago from the hourly candle opened 10:00 UTC (01-01); TOKEN_REPORT_STATE lines in memory/logs/ (last report: 2027-01-01 06:44 UTC, 27h ago; 7d: 2026-12-26; 30d: daily OHLCV, 2026-12-04)
- Not used: treasury (not configured)
