// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.23;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {Multisend} from "../src/Multisend.sol";

contract MultisendTest is Test {
    Multisend internal multisend;

    function setUp() public {
        multisend = new Multisend();
    }

    function testLogCallExecutedEvent() public {
        vm.recordLogs();

        address target = address(0xBEEF);
        uint256 value = 1 wei;
        bytes memory customCalldata =
            abi.encodeWithSignature("transfer(address,uint256)", address(0xCAFE), uint256(42));
        bytes memory encodedTx = abi.encodePacked(uint8(0), target, value, customCalldata.length, customCalldata);

        multisend.multiSend(encodedTx);

        Vm.Log[] memory logs = vm.getRecordedLogs();
        assertEq(logs.length, 1, "expected exactly one CallExecuted log");

        Vm.Log memory callExecuted = logs[0];
        bytes32 callExecutedTopic = keccak256("CallExecuted(address,uint256,bytes4,bytes)");
        assertEq(callExecuted.topics.length, 4, "CallExecuted should have four topics");
        assertEq(callExecuted.topics[0], callExecutedTopic, "incorrect event topic");

        address loggedTarget = address(uint160(uint256(callExecuted.topics[1])));
        uint256 loggedValue = uint256(callExecuted.topics[2]);
        bytes4 loggedSelector = bytes4(uint32(uint256(callExecuted.topics[3])));
        bytes4 expectedSelector = bytes4(keccak256("transfer(address,uint256)"));

        assertEq(loggedTarget, target, "mismatched target");
        assertEq(loggedValue, value, "mismatched value");
        assertEq(loggedSelector, expectedSelector, "mismatched selector");
        assertEq(callExecuted.data, customCalldata, "mismatched calldata payload");

        emit log_named_address("CallExecuted.to", loggedTarget);
        emit log_named_uint("CallExecuted.value", loggedValue);
        emit log_named_bytes("CallExecuted.selector", abi.encodePacked(loggedSelector));
        emit log_named_bytes("CallExecuted.data", callExecuted.data);
    }
}
