//SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

// Useful for debugging. Remove when deploying to a live network.
import "forge-std/console.sol";

// Use openzeppelin to inherit battle-tested implementations (ERC20, ERC721, etc)
// import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * A smart contract that allows changing a state variable of the contract and tracking the changes
 * It also allows the owner to withdraw the Ether in the contract
 * @author BuidlGuidl
 */
contract YourContract {
    // State Variables
    address public immutable owner;

    mapping(address => uint256) public userDonations;

    // Events: a way to emit log statements from smart contract that can be listened to by external parties
    event UserDonate(address indexed donator, uint256 value);

    // Constructor: Called once on contract deployment
    // Check packages/foundry/deploy/Deploy.s.sol
    constructor(address _owner) {
        owner = _owner;
    }

    // Modifier: used to define a set of rules that must be met before or after a function is executed
    // Check the withdraw() function
    modifier isOwner() {
        // msg.sender: predefined variable that represents address of the account that called the current function
        require(msg.sender == owner, "Not the Owner");
        _;
    }

    // Array to keep track of all unique donators (iterable)
    address[] public donators;

    // Internal helper to check if address is already in donators array
    function _isDonator(address _addr) internal view returns (bool) {
        for (uint256 i = 0; i < donators.length; i++) {
            if (donators[i] == _addr) {
                return true;
            }
        }
        return false;
    }

    /**
     * @notice Allows any user to donate ETH to the contract.
     * The donation amount is added to the user's total in userDonations mapping.
     * Emits a UserDonate event.
     * Adds the donator to the donators array if not already present.
     */
    function donate() external payable {
        require(msg.value > 0, "Donation must be greater than 0");
        userDonations[msg.sender] += msg.value;

        // Add to donators array if not already present
        if (!_isDonator(msg.sender)) {
            donators.push(msg.sender);
        }

        emit UserDonate(msg.sender, msg.value);
    }

    /**
     * @notice Returns the address of the current top donator (by total donated amount).
     * If there are no donators, returns address(0).
     */
    function getTopDonator() external view returns (address, uint256) {
        address topDonator = address(0);
        uint256 highestDonation = 0;
        for (uint256 i = 0; i < donators.length; i++) {
            uint256 donation = userDonations[donators[i]];
            if (donation > highestDonation) {
                highestDonation = donation;
                topDonator = donators[i];
            }
        }
        return (topDonator, highestDonation);
    }

    /**
     * Function that allows the owner to withdraw all the Ether in the contract
     * The function can only be called by the owner of the contract as defined by the isOwner modifier
     */
    function withdraw() public isOwner {
        (bool success, ) = owner.call{value: address(this).balance}("");
        require(success, "Failed to send Ether");
    }

    /**
     * Function that allows the contract to receive ETH
     */
    receive() external payable {}

    /**
     * @notice Returns the list of all donator addresses.
     */
    function getDonators() external view returns (address[] memory) {
        return donators;
    }

    /**
     * @notice Returns the total donation amount for a given user.
     */
    function getUserDonation(address user) external view returns (uint256) {
        return userDonations[user];
    }
}
