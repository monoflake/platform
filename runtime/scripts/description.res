/*** The runtimes' description, passed to Docker Hub through the step's output; written here, as
 * the repository's own GitHub description is the platform's. */
@module("node:fs") external appendFileSync: (string, string) => unit = "appendFileSync"

let description = "OCI images of workerd and wasmtime."

let main = () => {
  let output = Host.env->Dict.get("GITHUB_OUTPUT")->Option.getOrThrow
  appendFileSync(output, `text=${description}\n`)
}

main()
