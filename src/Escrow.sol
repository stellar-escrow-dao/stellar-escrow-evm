// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title StellarEscrow EVM — minimal escrow primitive
contract Escrow {
    enum State { AWAITING_PAYMENT, FUNDED, COMPLETE, DISPUTED, REFUNDED }

    struct Trade {
        address buyer;
        address seller;
        address arbitrator;
        uint256 amount;
        State state;
    }

    uint256 public nextId;
    mapping(uint256 => Trade) public trades;

    event Created(uint256 indexed id, address buyer, address seller);
    event Funded(uint256 indexed id, uint256 amount);
    event Released(uint256 indexed id);
    event Refunded(uint256 indexed id);
    event Disputed(uint256 indexed id);

    function create(address seller, address arbitrator) external returns (uint256 id) {
        id = nextId++;
        trades[id] = Trade(msg.sender, seller, arbitrator, 0, State.AWAITING_PAYMENT);
        emit Created(id, msg.sender, seller);
    }

    function fund(uint256 id) external payable {
        Trade storage t = trades[id];
        require(msg.sender == t.buyer && t.state == State.AWAITING_PAYMENT, "invalid");
        t.amount = msg.value;
        t.state = State.FUNDED;
        emit Funded(id, msg.value);
    }

    function release(uint256 id) external {
        Trade storage t = trades[id];
        require(msg.sender == t.buyer && t.state == State.FUNDED, "invalid");
        t.state = State.COMPLETE;
        payable(t.seller).transfer(t.amount);
        emit Released(id);
    }

    function refund(uint256 id) external {
        Trade storage t = trades[id];
        require(msg.sender == t.arbitrator && t.state == State.DISPUTED, "invalid");
        t.state = State.REFUNDED;
        payable(t.buyer).transfer(t.amount);
        emit Refunded(id);
    }

    function dispute(uint256 id) external {
        Trade storage t = trades[id];
        require(msg.sender == t.buyer || msg.sender == t.seller, "invalid");
        require(t.state == State.FUNDED, "invalid");
        t.state = State.DISPUTED;
        emit Disputed(id);
    }
}
