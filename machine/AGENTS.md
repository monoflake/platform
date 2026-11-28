# AGENTS.md

NixOS for running containers, the module every machine of a deployment imports, MIT OR Apache-2.0.
It stands in monoflake/platform as `machine/`, merged with its history, its flake reached as
`github:monoflake/platform?dir=machine`. Read it after the workspace's `AGENTS.md` and the
platform's; it holds only what is the machine's own, and its rules are in [docs/](docs/).

## What belongs here

**What is generic about a machine sinks into this repository; a deployment's repository keeps only
its private specifics**. An option, its mechanics, its defaults, its validation, a preset of public
facts such as a resolver's or a time source's address, and a derivation that takes a deployment's
data are written here; the deployment chooses values and holds its data, as monoflake/cloud does.
Nothing private enters this repository: no name of a deployment's machine, no address, no port range
a router forwards, no tailnet's name and no fact of a provider's account.
