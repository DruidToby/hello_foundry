// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MapBank {
    mapping(address => uint256) public balances;

    uint256 public constant MIN_DEPOSIT = 0.001 ether;

    error TooSmall(uint256 sent, uint256 minimum);
    error NotEnough(uint256 requested, uint256 available);
    error SendFailed();

    event Deposited(address indexed who, uint256 amount);

    function deposit() public payable {
        if (msg.value < MIN_DEPOSIT) {
            revert TooSmall(msg.value, MIN_DEPOSIT);
        }
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) public {
        if (amount > balances[msg.sender]) {
            revert NotEnough(amount, balances[msg.sender]);
        }

        balances[msg.sender] -= amount;

        (bool ok,) = payable(msg.sender).call{value: amount}("");
        if (!ok) revert SendFailed();
    }

    function balanceOf(address who) public view returns (uint256) {
        return balances[who];
    }
}
