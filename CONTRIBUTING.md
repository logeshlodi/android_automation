# Contributing

1. Fork and create a branch from `main`.
2. `bundle install && npm ci`.
3. Make the change; keep the learning flow (see `docs/LEARNING-ROADMAP.md`) and explain *why* in comments for new concepts.
4. `bundle exec rake` must pass (RuboCop, unit tests, every step defined).
5. If you changed steps or features, run them on an emulator: `scripts/run-android-tests.sh`.
6. Open a pull request using the template. CI runs the full suite on an Android emulator.
