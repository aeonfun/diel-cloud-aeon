---
type: Skill
name: Tweet Digest
category: basics
description: Account-based digest of recent tweets from tracked X/Twitter accounts. Sibling to fetch-tweets (keyword) and tweet-roundup (topic).
var: ""
tags: [social]
requires: [XAI_API_KEY]
---
> **${var}** — Optional. If set, restrict to that single account (or topic filter). If empty, processes every account in `memory/topics/tracked-accounts.yml`.

This skill is the **account-based** sibling in the tweet-fetcher family:

| Skill | Axis | Input |
|---|---|---|
| `fetch-tweets` | keyword / query | `${var}` is the search query |
| `tweet-roundup` | topic | groups recent tweets by topic |
| `tweet-digest` (this) | **account** | reads a list of handles from `memory/topics/tracked-accounts.yml` |

Use this skill when you care about "what did *these specific people* post" rather than "what's anyone saying about X."

## Voice

If `soul/SOUL.md` and `soul/STYLE.md` are populated, read both and match the operator's voice for the per-tweet one-sentence takes. If they are empty templates or absent, write the takes in a clear, direct, neutral tone — no hedging, no editorializing beyond what the tweet itself says.

## Config

Reads `memory/topics/tracked-accounts.yml`. If the file is missing or `accounts: []`, log `TWEET_DIGEST_NO_CONFIG` and exit (no notification).

```yaml
# memory/topics/tracked-accounts.yml
accounts:
  - handle: vitalikbuterin
    why: ethereum core thinking
  - handle: balajis
    why: macro + tech narratives
  - handle: <handle>
    why: <one-line reason — used to give the digest grouping context>
```

The `why` field is optional but useful — it's the grouping/context label in step 2.

## Steps

Read `memory/MEMORY.md` for context and the last 2 days of `memory/logs/` to dedup recent tweets.

### 1. Fetch recent tweets per account

For each `handle` in the config (or just the one from `${var}` if set):

**Source: xAI Grok `x_search`.** twitterapi.io shut down for good on 2026-12-19 (every call returns HTTP 410), so Grok's `x_search` is the only X source. Call it **in-run** with `./secretcurl` (the literal `{XAI_API_KEY}` placeholder - never `$XAI_API_KEY`; see CLAUDE.md -> Network & Secrets).

Each Bash call is one command with every value written in literally: no `VAR=$(...)`, no `$HANDLE`, no loop, no `>` redirect, no `$name` inside a jq filter (the run refuses all of those). Build the body with a literal `jq -n` filter, the handle written in, and pipe it straight into the send in one call; it prints `http=<code>` before you parse:

```bash
jq -n '{model:"grok-4-1-fast", input:[{role:"user",content:"Search X for the latest tweets from @<HANDLE> in the last 3 days. Return the 5 most interesting or substantive tweets. For each: full text, date, direct link (https://x.com/<HANDLE>/status/ID). Skip retweets of others. Only posts the search actually returned; never invent ids or text."}], tools:[{type:"x_search"}]}' \
  | ./secretcurl -m 90 -s -o /tmp/xai-td-out.json -w 'http=%{http_code}\n' -X POST "https://api.x.ai/v1/responses" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer {XAI_API_KEY}" \
  --data-binary @-
```

Then parse `/tmp/xai-td-out.json` for the tweets; keep only links of the form `https://x.com/<HANDLE>/status/<digits>`. If `XAI_API_KEY` is not on the run notes' "Keys set for this run" line (never test a key with a shell command: those calls are refused), log `TWEET_DIGEST_NO_KEY: skill requires XAI_API_KEY` and exit (no notification). On a non-2xx `http`, a `--max-time` timeout, or a 200 with an empty body, record the real reason (`http-<code>` / `timeout` / `empty`) and skip that handle - never blame a "sandbox".

**Dedup:** grep the last 2 days of `memory/logs/` for `https://x.com/` URLs already reported. Drop any candidate URL that's already been seen.

### 2. Group by theme, not by account

Walk the candidate set across all accounts. Identify 2–4 themes (e.g. "L2 design decisions", "macro / rates", "AI model releases", "regulation"). Each tweet maps to one theme. A `why:` label from the config can seed theme naming when an account is a single-topic feed.

### 3. Write a one-sentence take per notable tweet

The take states **what the tweet says**, not your opinion of it. Voice per the Voice section above.

### 4. Format and notify

Send via `./notify` (under 4000 chars):

```
*Tweet Digest: ${today}*

*Theme: <theme>*
@handle: <one-sentence summary> - [link](url)
@handle: <one-sentence summary> - [link](url)

*Theme: <theme>*
...
```

### 5. Log

Append to `memory/logs/${today}.md` with the tweet URLs reported (so the next run can dedup). If no notable tweets found across all tracked accounts: log `TWEET_DIGEST_OK` and end (no notification).

## Fetching - in-run, no prefetch

Auth'd calls run **in-run** via `./secretcurl` with the literal `{XAI_API_KEY}` placeholder (X.AI Grok `x_search`); see step 1 and CLAUDE.md -> Network & Secrets. There is **no** prefetch/cache step - the retired `.xai-cache/` + `scripts/prefetch-xai.sh` pattern no longer exists; do not reference it.

## Environment Variables

- `XAI_API_KEY` - required. X.AI API key for Grok's `x_search` tool (twitterapi.io shut down 2026-12-19).
