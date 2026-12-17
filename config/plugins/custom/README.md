This directory holds machine-local additions alongside the six main plugin
modules. `default.nix` enables Cloak for dotenv files, Typst editing and
preview, and bundles `markdownlint-cli`.

It also imports `ai.nix`, which enables Minuet ghost text from a LAN or hosted
model and Sidekick for AI coding CLIs in a terminal split. See
[AI completion](../../../README.md#ai-completion) for provider precedence and
when completion sends code off-machine.
