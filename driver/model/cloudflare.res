/** driver(cloudflare), what an account's Workers, D1 and R2 give, made through Cloudflare's API. */
let driver: Made.driver = {
  grounds: [#cloudflare],
  management: #rescript,
  implements: [
    {
      kind: #function,
      contract: "deployments",
      language: #rescript,
      as_: "a Worker of each deployment, made through Cloudflare's API",
      uses: ["envelope*"],
      samples: [
        "../tests/kinds/deployments/deploys.json",
        "../tests/kinds/deployments/lifecycle.json",
      ],
    },
    {kind: #instance, contract: "deployments", language: #rescript, as_: "a Durable Object"},
    // A Worker over the binding's one bucket, counted in D1, each named by the records, nrs5v.
    {
      kind: #object,
      contract: "object",
      language: #rescript,
      as_: "a Worker over R2",
      uses: ["envelope*", "codec*", "keys*"],
      takes: [{language: #rescript, name: "wrangler", major: "4"}],
      samples: [
        "../tests/kinds/objects/listing.json",
        "../tests/kinds/objects/ranges.json",
        "../tests/kinds/objects/writes.json",
      ],
    },
    // The Worker `database`, the binding's one D1 database, its item in the driver's D1, nrs5v.
    {
      kind: #database,
      contract: "database",
      language: #rescript,
      as_: "a Worker over D1",
      uses: ["envelope*", "codec*", "keys*"],
      takes: [{language: #rescript, name: "wrangler", major: "4"}],
      samples: [
        "../tests/kinds/databases/statements.json",
        "../tests/kinds/databases/batches.json",
        "../tests/kinds/databases/limits.json",
        "../tests/kinds/databases/rewinds.json",
      ],
    },
  ],
  runtimes: [{name: "workers", takes: "modules", stands: ["isolate"]}],
  // The Worker `driver`, serving the management and the function kind, bundled by wrangler, nrs5v.
  program: {
    language: #rescript,
    uses: ["envelope*", "codec*", "keys*"],
    takes: [{language: #rescript, name: "wrangler", major: "4"}],
    serves: ["driver-cloudflare-function", "driver-cloudflare-management"],
    samples: [
      "../tests/kinds/management/lists.json",
      "../tests/kinds/management/graces.json",
      "../tests/kinds/management/ends.json",
      "../tests/kinds/deployments/lifecycle.json",
    ],
  },
}
