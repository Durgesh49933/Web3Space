// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title ContactProject - on-chain contact & donation storage for Web3Space
/// @author Durgesh
/// @notice Stores lightweight contact messages on-chain (public). Accepts optional tips/donations with each message.
/// @dev Simple owner pattern included. Not using OZ imports so it's drop-in friendly.
contract ContactProject {
    /* ========== EVENTS ========== */
    /// Emitted when a new message is stored
    event MessageStored(
        uint256 indexed id,
        address indexed sender,
        uint256 timestamp,
        string name,
        string indexed ipfsHash,
        uint256 value
    );

    /// Emitted when contract owner withdraws balance
    event Withdrawn(address indexed to, uint256 amount);

    /// Emitted when a message is removed by owner
    event MessageDeleted(uint256 indexed id);

    /* ========== STRUCTS ========== */
    struct Message {
        uint256 id;
        address sender;
        uint256 timestamp;
        string name;       // short name or handle
        string email;      // WARNING: public on-chain
        string message;    // WARNING: public on-chain
        string ipfsHash;   // optional pointer to full/encrypted message
        uint256 value;     // tip sent with message (in wei)
        bool exists;
    }

    /* ========== STATE ========== */
    address public owner;
    uint256 private _nextId;
    uint256 public totalMessages;
    uint256 public totalDonations; // total wei received via submitMessage

    // id => Message
    mapping(uint256 => Message) private messages;

    // sender => list of message ids
    mapping(address => uint256[]) private messagesBySender;

    // toggle whether public getters are allowed (owner can restrict if desired)
    bool public publicRead = true;

    /* ========== ERRORS ========== */
    error NotOwner();
    error MessageTooLong();
    error NameTooLong();
    error EmailTooLong();
    error MessageNotFound();
    error ReadDisabled();

    /* ========== CONSTANTS (limits to control gas & abuse) ========== */
    uint256 public constant MAX_NAME_LEN = 64;     // characters
    uint256 public constant MAX_EMAIL_LEN = 128;   // characters
    uint256 public constant MAX_MESSAGE_LEN = 1024; // characters

    /* ========== MODIFIERS ========== */
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier ensureLengths(
        string memory name,
        string memory email,
        string memory messageText
    ) {
        // Basic size checks to avoid huge on-chain strings (gas & DOS protection)
        if (bytes(name).length > MAX_NAME_LEN) revert NameTooLong();
        if (bytes(email).length > MAX_EMAIL_LEN) revert EmailTooLong();
        if (bytes(messageText).length > MAX_MESSAGE_LEN) revert MessageTooLong();
        _;
    }

    /* ========== CONSTRUCTOR ========== */
    constructor() {
        owner = msg.sender;
        _nextId = 1;
    }

    /* ========== MAIN API ========== */

    /// @notice Submit a contact message. Optionally attach ETH as a tip/donation.
    /// @param name short name or handle
    /// @param email email address (public) - consider using IPFS for private content
    /// @param messageText the message body (public)
    /// @param ipfsHash optional IPFS / Arweave / CID that points to full/encrypted content
    /// @dev payable: msg.value will be recorded as `value` and count toward totalDonations.
    function submitMessage(
        string calldata name,
        string calldata email,
        string calldata messageText,
        string calldata ipfsHash
    ) external payable ensureLengths(name, email, messageText) returns (uint256) {
        uint256 id = _nextId++;

        Message memory m = Message({
            id: id,
            sender: msg.sender,
            timestamp: block.timestamp,
            name: name,
            email: email,
            message: messageText,
            ipfsHash: ipfsHash,
            value: msg.value,
            exists: true
        });

        messages[id] = m;
        messagesBySender[msg.sender].push(id);

        totalMessages += 1;
        if (msg.value > 0) {
            totalDonations += msg.value;
        }

        emit MessageStored(id, msg.sender, block.timestamp, name, ipfsHash, msg.value);
        return id;
    }

    /// @notice Returns a single message by id
    /// @dev If publicRead is false, only owner can call
    function getMessage(uint256 id) public view returns (
        uint256,
        address,
        uint256,
        string memory,
        string memory,
        string memory,
        string memory,
        uint256
    ) {
        if (!publicRead && msg.sender != owner) revert ReadDisabled();
        Message storage m = messages[id];
        if (!m.exists) revert MessageNotFound();
        return (
            m.id,
            m.sender,
            m.timestamp,
            m.name,
            m.email,
            m.message,
            m.ipfsHash,
            m.value
        );
    }

    /// @notice Returns list of message IDs for a sender
    /// @dev Useful for frontends to fetch messages in pages
    function getMessageIdsBySender(address sender) external view returns (uint256[] memory) {
        if (!publicRead && msg.sender != owner) revert ReadDisabled();
        return messagesBySender[sender];
    }

    /// @notice Returns multiple messages by ids (useful for batching in frontend)
    function getMessagesBulk(uint256[] calldata ids) external view returns (Message[] memory) {
        if (!publicRead && msg.sender != owner) revert ReadDisabled();
        Message[] memory out = new Message[](ids.length);
        for (uint i = 0; i < ids.length; i++) {
            Message storage m = messages[ids[i]];
            if (!m.exists) revert MessageNotFound();
            out[i] = m;
        }
        return out;
    }

    /* ========== OWNER ACTIONS ========== */

    /// @notice Withdraw contract balance to owner
    function withdraw() external onlyOwner {
        uint256 bal = address(this).balance;
        if (bal == 0) {
            emit Withdrawn(owner, 0);
            return;
        }

        // Note: using call to forward gas and allow EOA/contract recipients.
        (bool ok, ) = owner.call{value: bal}("");
        require(ok, "withdraw failed");
        emit Withdrawn(owner, bal);
    }

    /// @notice Delete a message by id (owner only) - useful to remove spam/abusive content
    function deleteMessage(uint256 id) external onlyOwner {
        Message storage m = messages[id];
        if (!m.exists) revert MessageNotFound();

        // mark removed
        delete messages[id];
        totalMessages -= 1;

        // remove id from messagesBySender (simple in-place removal; O(n))
        uint256[] storage ids = messagesBySender[m.sender];
        for (uint i = 0; i < ids.length; i++) {
            if (ids[i] == id) {
                ids[i] = ids[ids.length - 1];
                ids.pop();
                break;
            }
        }

        emit MessageDeleted(id);
    }

    /// @notice Change contract owner
    function setOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "zero address");
        owner = newOwner;
    }

    /// @notice Toggle whether public reads are allowed
    function setPublicRead(bool enabled) external onlyOwner {
        publicRead = enabled;
    }

    /* ========== UTILITIES ========== */

    receive() external payable {
        // accept ETH directly — count as donation but not tied to a message
        totalDonations += msg.value;
    }

    fallback() external payable {
        totalDonations += msg.value;
    }

    /// @notice Simple helper to check balance of the contract
    function contractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
