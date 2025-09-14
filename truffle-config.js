const solcVersion = "0.7.0"

module.exports = {
  networks: {
    development: {
      host: "127.0.0.1",
      port: 8545,
      network_id: "*",
      gas: 6721975,
      gasPrice: 20000000000,
      // Add the following flag to use the fallback implementation of WebSocket
      websocket: true,
    },
  },

  mocha: {
    reporter: 'spec',
    timeout: 100000,
  },
  compilers: {
    solc: {
      version: "0.7.0", // Ensure this matches an available version
      settings: {
        optimizer: {
          enabled: true,
          runs: 200
        }
      }
    }
  }
}