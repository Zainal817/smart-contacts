const { toBN } = require('./web3') 
require('./chai')

module.exports.ADDRESS_ZERO = '0x0000000000000000000000000000000000000000';
module.exports.BYTES32_ZERO = '0x0000000000000000000000000000000000000000000000000000000000000000';
module.exports.BYTES_ZERO = '0x0';

module.exports.getBalance = async addr => toBN(await web3.eth.getBalance(addr));
