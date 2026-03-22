// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.33;

contract BasicERC20 {
    function name() public view returns (string) {
        return "BasicToken";
    }

    function symbol() public view returns (string) {
        return "BST";
    }

    function decimals() public view returns (uint8) {
        return 8;
    }

    function totalSupply() public view returns (uint256) {
        return 1000000000;
    }

    function balanceOf(address _owner) public view returns (uint256 balance) {
        return _owner;
    }

    function transfer(address _to, uint256 _value) public returns (bool success) {
        (bool success, ) = 
    }
}