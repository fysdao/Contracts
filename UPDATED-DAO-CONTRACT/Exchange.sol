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
    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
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
    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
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
    function mod(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

interface IBEP20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(
        address from,
        address to,
        uint amount
    ) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address account) external view returns (uint);
    function decimals() external view returns (uint8);
    function transferOwnership(address newOwner) external returns (bool);
    function mint(uint256 amount) external returns (bool);
    function totalSupply() external view returns (uint256);
}

interface IStaker {
    function depositForUser(
        uint256 _pid,
        address _user,
        uint256 _amount
    ) external;
    function BYD_POOL_ID() external view returns (uint256);
    function userInfo(uint256 pid, address user) 
        external 
        view 
        returns (
            uint256 amount,
            uint256 rewardDebt,
            uint256 lastRewardBlock,
            uint256 lastWithdrawal
        );
}

interface IFYSCollection {
    function mint(string memory ipfsmetadata, address to, uint _qty) external;
    function balanceOf(
        address account,
        uint256 id
    ) external view returns (uint256);
    function balanceOfBatch(
        address[] calldata accounts,
        uint256[] calldata ids
    ) external view returns (uint256[] memory);
    function setApprovalForAll(address operator, bool approved) external;
    function isApprovedForAll(
        address account,
        address operator
    ) external view returns (bool);
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 value,
        bytes calldata data
    ) external;
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] calldata ids,
        uint256[] calldata values,
        bytes calldata data
    ) external;
    function _tokenID() external view returns (uint256);
}

interface IMasterTreasury {
    function getUserEligibleToExchange(
        address _user
    ) external view returns (bool);
    function exchangeUSDT(bool _isIn, uint256 _amount) external;
    function distributeNFTrewards(address _user, uint256 _amount) external;
    function distributeProductrewards(address _user, address _referrer, uint256 _amount) external;
    
}

interface IBVault {
    function depositFor(uint256 amount, address _user, uint _type) external;
    function getFeeConfiguration() external view returns (uint256, uint256);
    function exchangeByd(bool _isIn, uint256 amount) external;
    function getBalance(address userAddr ) external view returns (uint256);
}
/**
* @dev Implementation of the {IERC165} interface.
*
* Contracts that want to implement ERC165 should inherit from this contract and override {supportsInterface} to check
* for the additional interface id that will be supported. For example:
*
* ```solidity
* function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
*     return interfaceId == type(MyInterface).interfaceId || super.supportsInterface(interfaceId);
* }
* ```
*
* Alternatively, {ERC165Storage} provides an easier to use but more expensive implementation.
*/
 
interface IERC165Upgradeable {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
 
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

/**
* @dev Interface that must be implemented by smart contracts in order to receive
* ERC-1155 token transfers.
*/
interface IERC1155ReceiverUpgradeable is IERC165Upgradeable {
    /**
     * @dev Handles the receipt of a single ERC1155 token type. This function is
     * called at the end of a `safeTransferFrom` after the balance has been updated.
     *
     * NOTE: To accept the transfer, this must return
     * `bytes4(keccak256("onERC1155Received(address,address,uint256,uint256,bytes)"))`
     * (i.e. 0xf23a6e61, or its own function selector).
     *
     * @param operator The address which initiated the transfer (i.e. msg.sender)
     * @param from The address which previously owned the token
     * @param id The ID of the token being transferred
     * @param value The amount of tokens being transferred
     * @param data Additional data with no specified format
     * @return `bytes4(keccak256("onERC1155Received(address,address,uint256,uint256,bytes)"))` if transfer is allowed
     */
    function onERC1155Received(
        address operator,
        address from,
        uint256 id,
        uint256 value,
        bytes calldata data
    ) external returns (bytes4);
 
    /**
     * @dev Handles the receipt of a multiple ERC1155 token types. This function
     * is called at the end of a `safeBatchTransferFrom` after the balances have
     * been updated.
     *
     * NOTE: To accept the transfer(s), this must return
     * `bytes4(keccak256("onERC1155BatchReceived(address,address,uint256[],uint256[],bytes)"))`
     * (i.e. 0xbc197c81, or its own function selector).
     *
     * @param operator The address which initiated the batch transfer (i.e. msg.sender)
     * @param from The address which previously owned the token
     * @param ids An array containing ids of each token being transferred (order and length must match values array)
     * @param values An array containing amounts of each token being transferred (order and length must match ids array)
     * @param data Additional data with no specified format
     * @return `bytes4(keccak256("onERC1155BatchReceived(address,address,uint256[],uint256[],bytes)"))` if transfer is allowed
     */
    function onERC1155BatchReceived(
        address operator,
        address from,
        uint256[] calldata ids,
        uint256[] calldata values,
        bytes calldata data
    ) external returns (bytes4);
}


contract Exchange is Initializable, OwnableUpgradeable {
    using SafeMath for uint256;

    struct PriceRounds {
        uint256 price;
        uint256 updatedOn;
    }

    struct Tier {
        string nftName;
        uint256 nftPower;
        uint256 nftId;
        uint256 nftPrice;
        uint256 nftQuantity;
        string nftUri;
    }


    struct Card {
        uint256 pid;
        string name;
        string description;
        uint256 price;
        uint256 shippingFee;
    }

    

    PriceRounds[] public priceRounds;
    mapping(uint256 => Tier) public tiers;
    uint256 public priceOfBydInUsdt; // 1 BYD = ? USDT
    uint256 public priceHistoryLength;
    IBEP20 public BYD;
    IBEP20 public USDT;
    address public MASTER_TREASURY;
    IBVault public BVault;
    IStaker public Staker;
    bool public openBuy;
    uint256 private MAX;
    IFYSCollection public NFT_COLLECTION;
    uint public TIER_SIZE; // starts from 1; due to NFT ID start from 1
    uint256 public totalPowerSupply;
    uint256 public bydInWalletPTS;
    uint256 public bydInPurchaseWalletPTS;
    uint256 public bydInStakingPTS;
    // uint256 public nftPurchaseQty;
    Card[] public cards;
    mapping(address => uint256[]) public userPurchases;

    bool public isPaused;
    uint256 public minSell;
    uint256 public maxSell;
    mapping(address => uint256) public lastSoldAmount;
    mapping(address => uint256) public lastSoldTimestamp;


    event Buy(address indexed _user, uint256 amount, address indexed receiver);
    event Sell(address indexed user, uint256 amount, address indexed receiver);
    event TierPurchase(address indexed _user, uint256 qty, uint256 _tokenID);

    function initialize() public initializer {
        __Ownable_init(msg.sender);
        MAX = 115792089237316195423570985008687907853269984665640564039457584007913129639935;
        TIER_SIZE = 1;
    }
    function setEnvironment(
        address _master_treasury,
        IBVault _bydVault,
        IStaker _staker,
        address _collection
    ) external onlyOwner {
        MASTER_TREASURY = _master_treasury;
        BVault = _bydVault;
        Staker = _staker;
        NFT_COLLECTION = IFYSCollection(_collection);
        USDT.approve(MASTER_TREASURY, MAX);
        BYD.approve(address(Staker), MAX);
        BYD.approve(address(BVault), MAX);
    }

    function setPower( uint256 _bydInWalletPTS,
    uint256 _bydInPurchaseWalletPTS , uint256 _bydInStakingPTS) external onlyOwner {
        bydInWalletPTS = _bydInWalletPTS;
        bydInPurchaseWalletPTS = _bydInPurchaseWalletPTS;
        bydInStakingPTS = _bydInStakingPTS;
    }

    function setOpenBuy(bool _value) external onlyOwner {
        openBuy = _value;
    }

    function setPriceOfByd(uint256 _priceOfByd) external onlyOwner {
        priceOfBydInUsdt = _priceOfByd; // multiplied by 100
        priceRounds.push(
            PriceRounds({
                price: _priceOfByd,
                updatedOn: block.timestamp // now
            })
        );
        priceHistoryLength = priceRounds.length;
    }

    function setTokens(IBEP20 _byd, IBEP20 _usdt) external onlyOwner {
        USDT = _usdt;
        BYD = _byd;
    }

    function getEqualientToken(
        uint256 _tokenIn,
        uint256 _tokenOut,
        uint256 _amount
    ) public pure returns (uint256) {
        return
            _tokenIn > _tokenOut
                ? _amount.mul(1).div((10 ** (_tokenIn).sub(_tokenOut)))
                : _amount.mul(1).mul((10 ** (_tokenOut).sub(_tokenIn)));
    }

    function getTotalPriceRounds() public view returns (PriceRounds[] memory) {
        return priceRounds;
    }

    function getAmountsOut(
        bool _isBuy,
        uint256 _amountIn
    ) public view returns (uint256) {
        uint256 _amountOut = 0;
        if (_isBuy) {
            _amountOut = getEqualientToken(
                USDT.decimals(),
                BYD.decimals(),
                ((_amountIn.mul(10 ** 18)).div(priceOfBydInUsdt))
            );
        } else {
            _amountOut = getEqualientToken(
                BYD.decimals(),
                USDT.decimals(),
                (_amountIn.mul(priceOfBydInUsdt)).div(10 ** 18)
            );
        }
        return _amountOut;
    }

    function buyBYD(uint256 _amount) external {
        require(
            IMasterTreasury(MASTER_TREASURY).getUserEligibleToExchange(
                msg.sender
            ),
            "Exchange: User is not eligible to exchange BYD"
        );
        require(
            USDT.transferFrom(msg.sender, address(this), _amount),
            "Exchange: USDT transfer failed."
        );
        require(_amount > 0, "Invalid swap amount !");
        // USDT.approve(MASTER_TREASURY, _amount);
        IMasterTreasury(MASTER_TREASURY).exchangeUSDT(true, _amount);

        uint256 _amountOut = getAmountsOut(true, _amount);
        BVault.exchangeByd(false, _amountOut);

        emit Buy(msg.sender, _amountOut, address(Staker));
        if (!openBuy) {
            // User cannot claim directly to wallet
            // BYD.approve(address(Staker),_amountOut);
            Staker.depositForUser(Staker.BYD_POOL_ID(), msg.sender, _amountOut);
        } else {
            // User can claim directly to wallet
            BYD.transfer(msg.sender, _amountOut);
        }
    }

    function sellBYD(uint256 _amount) external {
        require(!isPaused , "SELL:BYD Paused !");
        require(_amount <= maxSell,"BYD: SELL LIMIT REACHED !");
        require(_amount > 0, "Invalid swap amount !");
        if(lastSoldAmount[msg.sender].add(_amount) >= maxSell){
            require(block.timestamp > lastSoldTimestamp[msg.sender].add(86400),"BYD: SELL DAY LIMIT REACHED, Try after 24 hrs !");
            lastSoldAmount[msg.sender] = 0;
        } 
        lastSoldAmount[msg.sender] = lastSoldAmount[msg.sender].add(_amount);
        lastSoldTimestamp[msg.sender] = block.timestamp;
        require(
            IMasterTreasury(MASTER_TREASURY).getUserEligibleToExchange(
                msg.sender
            ),
            "Exchange: User is not eligible to exchange BYD"
        );
        require(
            BYD.transferFrom(msg.sender, address(this), _amount),
            "Exchange: BYD transfer failed."
        );
        // BYD.approve(address(BVault), _amount);
        BVault.exchangeByd(true, _amount);

        uint256 _amountOut = getAmountsOut(false, _amount);
        IMasterTreasury(MASTER_TREASURY).exchangeUSDT(false, _amountOut);

        USDT.transfer(msg.sender, _amountOut);

        emit Sell(msg.sender, _amountOut, msg.sender);
    }

    function createTier(
        string memory nftName,
        uint256 nftPower,
        uint256 nftPrice,
        uint256 nftQuantity,
        string memory nftUri
    ) external onlyOwner {
        TIER_SIZE = NFT_COLLECTION._tokenID();
        Tier storage tier = tiers[NFT_COLLECTION._tokenID()];
        tier.nftName = nftName;
        tier.nftPower = nftPower;
        totalPowerSupply = totalPowerSupply.add(nftPower * nftQuantity);
        tier.nftPrice = nftPrice; // mostly in USDT
        tier.nftQuantity = nftQuantity;
        tier.nftUri = nftUri;
        tier.nftId = NFT_COLLECTION._tokenID();
        NFT_COLLECTION.mint(nftUri, address(this), nftQuantity);
    }

    function setTier(
        uint256 _tokenID,
        uint256 nftPower,
        uint256 nftPrice
    ) external onlyOwner {
        Tier storage tier = tiers[_tokenID];
        totalPowerSupply = totalPowerSupply.sub(
            tier.nftPower * tier.nftQuantity
        );
        tier.nftPower = nftPower;
        totalPowerSupply = totalPowerSupply.add(nftPower * tier.nftQuantity);
        tier.nftPrice = nftPrice; // mostly in USDT
    }

    function getTier(uint256 _tierId) public view returns (Tier memory) {
        return tiers[_tierId];
    }

    function getNFTPower(address _user) public view returns (uint256) {
        uint256 _power = 0;
        for (uint256 i = 1; i <= TIER_SIZE; i++) {
            _power += tiers[i].nftPower * NFT_COLLECTION.balanceOf(_user, i);
        }
        return _power;
    }

    function getTotalPowerSupply() public view returns (uint256) {
        uint256 nftPowers = totalPowerSupply;
        uint256 tokenPowers = BYD.totalSupply().mul(bydInWalletPTS);
        uint256 purchaseWalletPowers = BYD.balanceOf(address(BVault)).mul(bydInPurchaseWalletPTS);
        uint256 stakingPowers = BYD.balanceOf(address(Staker)).mul(bydInStakingPTS);
        return nftPowers.add(tokenPowers).add(purchaseWalletPowers).add(stakingPowers);
    }

    function getTotalUserPower(address _user) public view returns (uint256) {
        uint256 _power = 0;
        for (uint256 i = 1; i <= TIER_SIZE; i++) {
            _power += tiers[i].nftPower * NFT_COLLECTION.balanceOf(_user, i);
        }
        uint256 tokenPowers = BYD.balanceOf(_user).mul(bydInWalletPTS);
        uint256 purchaseWalletPowers = BVault.getBalance(_user).mul(bydInPurchaseWalletPTS);
        (uint256 amount, , ,) = Staker.userInfo(Staker.BYD_POOL_ID() , _user);
        uint256 stakingPowers = amount.mul(bydInStakingPTS);
        return _power.add(tokenPowers).add(purchaseWalletPowers).add(stakingPowers);
    }

    function buyTier(uint256 _tokenID, uint256 _nftQuantity) external {
        require(NFT_COLLECTION.balanceOf(msg.sender, _tokenID) <= 1 , "Exchange: User already buy");
        require(
            IMasterTreasury(MASTER_TREASURY).getUserEligibleToExchange(
                msg.sender
            ),
            "Exchange: User is not eligible to exchange BYD"
        );
        require(
            _nftQuantity <= tiers[_tokenID].nftQuantity,
            "Exchange: Insufficient NFT quantity"
        );
        uint256 _amount = (tiers[_tokenID].nftPrice * _nftQuantity);
        require(
            _amount <= USDT.balanceOf(msg.sender),
            "Exchange: Insufficient USDT balance"
        );
        USDT.transferFrom(msg.sender, MASTER_TREASURY, _amount);
        NFT_COLLECTION.safeTransferFrom(
            address(this),
            msg.sender,
            _tokenID,
            _nftQuantity,
            ""
        );
        IMasterTreasury(MASTER_TREASURY).distributeNFTrewards(
            msg.sender,
            _amount
        );
        emit TierPurchase(msg.sender, _nftQuantity, _tokenID);
    }

        function sendNft(uint256 _tokenID, uint256 _nftQuantity , address _user)external onlyOwner{
        require(NFT_COLLECTION.balanceOf(_user, _tokenID) <= 1 , "Exchange: User already hold");
        require(
            _nftQuantity <= tiers[_tokenID].nftQuantity,
            "Exchange: Insufficient NFT quantity"
        );
        NFT_COLLECTION.safeTransferFrom(
            address(this),
            _user,
            _tokenID,
            _nftQuantity,
            ""
        );
    }

    function onERC1155Received(address,address,uint256,uint256,bytes calldata) external pure virtual returns(bytes4) {
        return this.onERC1155Received.selector;
    }

    function addCard(
        string memory _name,
        string memory _description,
        uint256 _price,
        uint256 _shippingFee
    ) public {
        uint256 pid = cards.length;
        cards.push(
            Card({
                pid: pid,
                name: _name,
                description: _description,
                price: _price,
                shippingFee: _shippingFee
            })
        );
    }


    function getAllCards() public view returns (Card[] memory) {
        return cards;
    }


    function buyCard(uint256 _cid, address _referrer) public {
        require(_cid < cards.length && cards[_cid].price > 0 , "Card does not exist");
        uint256 _amount = cards[_cid].price.add(cards[_cid].shippingFee);
        require(
            _amount <= USDT.balanceOf(msg.sender),
            "Exchange: Insufficient USDT balance"
        );
        USDT.transferFrom(msg.sender, MASTER_TREASURY, _amount);
        require(
            IMasterTreasury(MASTER_TREASURY).getUserEligibleToExchange(
               _referrer
            ) ,
            "Exchange: Referrer is not eligible to Refer"
        );
        
        userPurchases[msg.sender].push(_cid);
        IMasterTreasury(MASTER_TREASURY).distributeProductrewards(
            msg.sender,
            _referrer,
            cards[_cid].price
        );
    }

    function getUserPurchases(address _user) public view returns (Card[] memory) {
        uint256[] memory ids = userPurchases[_user];
        Card[] memory purchased = new Card[](ids.length);

        for (uint256 i = 0; i < ids.length; i++) {
            purchased[i] = cards[ids[i]];
        }
        return purchased;
    }

    function setPaused(bool _pause) external onlyOwner {
        isPaused = _pause;
    }

    function setMinAndMaxSell(uint256 _min,uint256 _max) external onlyOwner {
        minSell = _min;
        maxSell = _max;
    }

}
