# Yenilik Algoritması

Ruby 3.4 CLI for comparing a user's software engineering decisions with a closed-set System 1 model, then mapping the trade-off to a TRIZ-inspired engineering principle.

## Installation and execution

Install Ruby 3.4 and confirm it is on your PATH:

```sh
ruby --version
```

Clone or download this repository. It uses only Ruby standard libraries, so no gem installation is required.

Set `GEMINI_API_KEY` in your environment to enable live scoring. In PowerShell, for the current session:

```powershell
$env:GEMINI_API_KEY = "your-key"
```

The CLI sends real requests to Google's Gemini Decisions API through the existing `DecisionClient`. A live API request through `DecisionClient` was successfully verified. The application makes three requests for each scenario. Each result is checked against the supplied options; `other` is included for every question. API/network errors fail closed and leave that step unscored. The displayed latency is measured end-to-end by this CLI.

Run the CLI from the repository directory:

```sh
ruby yenilik.rb
```

Without a key, the interactive journey still runs, but model scoring reports an unavailable API.

## Tests

```sh
ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"
```

## Fortune 500 and Jev research

**Verified Fortune 500 use case — Workday Sana:** Fortune lists Workday at **No. 430 on the 2026 Fortune 500**. In its October 2026 Sana announcement, Workday says Sana's task-adaptive interface is powered by TypeSafe Jev; examples include showing a paycheck card or a leave-request date picker. The New Stack reports that Jev chooses among Workday's predefined design-system components instead of having a generative model create a complete interface. Workday's chief AI officer said the usual full-interface generative approach was “quite slow” and described component selection as near-instant. The sourced motivation is therefore a closed-set UI selection task with latency needs; the articles give no measured Workday-vs-LLM benchmark or Workday-specific latency figures, so none are claimed here.

Sources:

- [Fortune: Workday company profile and 2026 Fortune 500 rank](https://fortune.com/company/workday/)
- [Workday: Sana announcement naming Jev](https://investor.workday.com/news-and-events/press-releases/news-details/2026/Sana-Is-the-New-Workday-Home-A-Dynamic-Agentic-Experience-Built-to-Finish-the-Work-Not-Just-Answer-Questions/default.aspx)
- [The New Stack: Workday's Jev use case and rationale](https://thenewstack.io/workday-is-using-typesafes-jev-to-build-user-interfaces-on-the-fly/)
- [Google DeepMind: Gemini Decisions API](https://blog.google/innovation-and-ai/technology/developers-tools/gemini-decisions-api/) (decision API options, probabilities, and reported latency)

## Sample scorecard

```text
=== KARNE ===
Niyet: API is slow and reviews are piling up
+-----------------+----------------------------------+---------+----------------------------------+---------+---------+
| Step            | Model choice                     | P       | Your choice                      | Penalty | ms      |
+-----------------+----------------------------------+---------+----------------------------------+---------+---------+
| Problem         | Slow response time               | 72.0%   | Slow response time               | 0       | 182     |
| Trade-off       | Memory / storage use increases   | 48.0%   | Infrastructure cost increases    | 1       | 176     |
| TRIZ solution   | Caching                          | 80.0%   | Caching                          | 0       | 169     |
+-----------------+----------------------------------+---------+----------------------------------+---------+---------+
Penalty: 1 | Level: TRIZ Explorer
TRIZ note: Store reusable results to reduce repeated work.
```

Numbers above are illustrative formatting only, not a live API response.

The TRIZ-inspired matrix narrows solution candidates by the selected negative effect and always includes `other`; the model does not receive the current user answer before choosing for that step.

The CLI supports multiple scenarios in one session. Enter a new intention after a scorecard; submit an empty intention to exit.
