# Machine

NixOS for running containers.  
A system tuned for OCI container runtimes.

![fastfetch on a machine](.github/assets/screenshot.webp)

Start one from the template:

```sh
nix flake init -t "github:monoflake/platform?dir=machine#machine"
```

Then set the disk, the memory, your SSH key and the [names and labels](docs/names.md) in
`configuration.nix`.

## License

MIT OR Apache-2.0 © 2026 [Canmi](https://canmi.net), as the rest of monoflake/platform: [LICENSE-MIT](../LICENSE-MIT) and [LICENSE-APACHE](../LICENSE-APACHE).
