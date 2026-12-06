# Project instructions

- Ruby 3.4; use only Ruby standard libraries (net/http, uri, json, minitest).
- Run the CLI with `ruby yenilik.rb`; run tests with `ruby -Itest -e "Dir['test/test_*.rb'].each { |f| require_relative f }"`.
- Never commit API keys. Set `GEMINI_API_KEY` in the shell environment.
- Keep choices closed-set and include `other` for fail-closed behavior.
- No monkey patches or `method_missing`; use explicit key access and handle API errors.
