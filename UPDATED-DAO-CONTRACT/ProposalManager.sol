// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     *
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}


interface IBEP20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint amount) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address account) external view returns (uint);
    function decimals() external view returns (uint8);
    function transferOwnership(address newOwner) external returns (bool);
    function mint(uint256 amount) external returns (bool); 
    

}

interface IExchange {
     function getTotalUserPower(address _user) external view returns (uint256);
}

contract ProposalManager is Initializable , OwnableUpgradeable {
    using SafeMath for uint256;

    struct Proposal{
        uint256 _pid;
        string title;
        string title_slug; // should be URL supported strings
        string shortDesc;
        string longDesc;
        address createdBy;
        uint256 startDate;
        uint256 endDate;
        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;
        uint8 status; // 0 - waiting for approval , 1 - isApproved , 2 - ended
        uint8 result; // 0 - failed, 1 - success, 2 - abstained, 
    }

    Proposal[] public proposals;
    mapping (string => bool) public proposalSlugs;
    mapping (string => uint256) public proposalIDs;
    mapping (uint256 => bool) public byPower;
    mapping (address => mapping( uint256 => bool)) public hasVoted;
    mapping (address => mapping( uint256 => uint8)) public votedFor;
    
    uint256 public MIN_WIN_PERCENTAGE; // 51 %
    uint256 public DIVISIOR;
    IExchange public exchange;


function initialize() public initializer {
        __Ownable_init(msg.sender);
        MIN_WIN_PERCENTAGE = 5100;
        DIVISIOR = 10 ** 4;
    }
    function setExchange(address _exchange) external onlyOwner {
        exchange = IExchange(_exchange);
    }

    function createProposal(string[] memory _infos, uint256 _start, uint256 _end, bool _byPower) external {
        require(!proposalSlugs[_infos[1]],"title slug already exists !");
        /* 
            0 - title
            1 - title_slug
            2 - shortDesc
            3 - longDesc
        */

        proposalSlugs[_infos[1]] = true;
        proposalIDs[_infos[1]] = proposals.length;
        byPower[proposals.length] = _byPower;
        proposals.push(Proposal({
            _pid: proposals.length,
            title: _infos[0],
            title_slug: _infos[1],
            shortDesc: _infos[2],
            longDesc: _infos[3],
            createdBy: msg.sender,
            startDate: _start,
            endDate: _end,
            forVotes: 0,
            againstVotes: 0,
            abstainVotes: 0,
            status: 0,
            result: 0
        }));

    }

    function approveProposal(uint256 _pid) external onlyOwner {
        proposals[_pid].status = 1; 
    }

    function getAllProposals() public view returns (Proposal[] memory) {
        return proposals;
    }

    function vote(uint8 _type, uint256 _pid) external {
        require(!hasVoted[msg.sender][_pid], "already voted !");
        require(proposals[_pid].status == 1, "Proposal is not approved yet !");
        require(proposals[_pid].startDate <= block.timestamp && block.timestamp <= proposals[_pid].endDate, "Proposal not live !");
        uint256 voteValue = byPower[_pid] ? exchange.getTotalUserPower(msg.sender) : 1;
        if(_type == 0){
            proposals[_pid].forVotes = proposals[_pid].forVotes.add(voteValue);
        } else if (_type == 1){
            proposals[_pid].againstVotes = proposals[_pid].againstVotes.add(voteValue);
        } else if (_type == 2){
            proposals[_pid].abstainVotes = proposals[_pid].abstainVotes.add(voteValue);
        }
        hasVoted[msg.sender][_pid] = true;
        votedFor[msg.sender][_pid] = _type;
    }

    function finaliseProposal(uint256 _pid) external {
        if(!(msg.sender == proposals[_pid].createdBy || msg.sender == owner())){
             require(block.timestamp > proposals[_pid].endDate, "Proposal is still live !");
        }

        uint256 totalVotes = proposals[_pid].forVotes.add(proposals[_pid].againstVotes).add(proposals[_pid].abstainVotes);
        require(totalVotes > 0, "No votes cast");
        require(proposals[_pid].status != 2, "Already finalized");
        proposals[_pid].status = 2;
        if(proposals[_pid].forVotes.mul(DIVISIOR).div(totalVotes) >= MIN_WIN_PERCENTAGE){
            proposals[_pid].result = 1;
        } else if (proposals[_pid].againstVotes.mul(DIVISIOR).div(totalVotes) >= MIN_WIN_PERCENTAGE){
            proposals[_pid].result = 0;
        } else {
            proposals[_pid].result = 2;
        }
    }

    function getProposalBySlug(string memory _slug)public view returns (Proposal memory) {
        return proposals[proposalIDs[_slug]];
    }
}
