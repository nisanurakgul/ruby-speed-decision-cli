# Yenilik Algoritması

Ruby 3.4 CLI for comparing a user's software engineering decisions with a closed-set System 1 model, then mapping the trade-off to a TRIZ-inspired engineering principle.

## Run

```sh
ruby yenilik.rb
```

Without a key the user journey and local tests work, but model scoring reports an unavailable API. Set `GEMINI_API_KEY` in the environment for live scoring (Google AI Studio). The program makes three requests to Gemini Decision 1. Each result is checked against the supplied options; `other` is included for every question. API/network errors fail closed and leave that step unscored. The displayed latency is measured end-to-end by this CLI.

```sh
# PowerShell
$env:GEMINI_API_KEY = "your-key"
ruby yenilik.rb
```

## Tests

```sh
ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"
```

## Fortune 500 and Jev research

**Evidence limit:** As of this research, public material does not identify a named Fortune 500 company with a verifiable Jev deployment and a detailed use case. TypeSafe's own financing post claims that roughly one-third of Fortune 500 companies use Jev, but does not name them; that aggregate claim cannot support a named company case study. I do not present an unnamed company as an established case.

The closest documented Jev deployment is **Jack & Jill**, a talent marketplace (not established by the source as a Fortune 500 company). TypeSafe's case study says it replaced Gemini 3.1 Flash Lite with Jev for candidate matching, reporting similar accuracy, 88% lower cost, and roughly 50% faster completion. This is a bounded ranking/selection step over candidate matches: a fixed-choice decision produces a machine-usable result. That workload favors a decision model over a generative LLM because it needs ranking/selection rather than explanatory prose; the reported cost and speed comparison is TypeSafe's own case study, not an independent benchmark. Thus the public sources support a real named Jev use case, and separately an unnamed Fortune 500 adoption claim, but do not establish that Jack & Jill is Fortune 500.

Sources:

- [TypeSafe: Jack & Jill Jev case study](https://typesafe.ai/blog/jack-jill-jev-case-study)
- [TypeSafe: Series AI announcement](https://typesafe.ai/blog/series-ai) (company's unnamed Fortune 500 adoption claim)
- [Google DeepMind: Gemini Decisions API](https://blog.google/innovation-and-ai/technology/developers-tools/gemini-decisions-api/) (decision API options, probabilities, and reported latency)

## Sample scorecard

```text
=== KARNE ===
Niyet: API is slow and reviews are piling up
Problem: model Slow response time (72.0%), you Slow response time → 0 penalty | 182 ms
Trade-off: model Memory / storage use increases (48.0%), you Infrastructure or operating cost increases → 1 penalty | 176 ms
TRIZ solution: model Caching (80.0%), you Caching → 0 penalty | 169 ms
Total penalty: 1 | Level: TRIZ Explorer
TRIZ note: Store reusable results to reduce repeated work.
```

Numbers above are illustrative formatting only, not a live API response.

The TRIZ-inspired matrix narrows solution candidates by the selected negative effect and always includes `other`; the model does not receive the current user answer before choosing for that step.

The CLI supports multiple scenarios in one session. Enter a new intention after a scorecard; submit an empty intention to exit.
