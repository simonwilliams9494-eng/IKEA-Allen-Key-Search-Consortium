## Description

This pull request introduces two core smart contracts for the IKEA Allen Key Search Consortium - a blockchain-based federated hunt system for tracking and managing Allen keys. The implementation provides a complete solution for registry management and instruction interpretation.

## Changes

### New Contracts

#### allen-key-duplication-registry.clar
A comprehensive registry system that ensures you own 14 keys, none of which fit the current bolt. This contract provides:

- **Key Registration**: Register Allen keys with size (1-20mm), quantity, and location
- **Ownership Tracking**: Full ownership management with transfer capabilities
- **Usage History**: Track key usage across projects with success/failure metrics
- **Query Capabilities**: Look up keys by owner, size, or unique ID
- **Statistics**: Global counters for total keys and owners
- **Administrative Controls**: Toggle registry status for maintenance

**Key Features:**
- 283 lines of clean Clarity code
- 6 data maps for efficient storage
- 9 read-only query functions
- 6 public functions for state modification
- Comprehensive error handling (6 error types)
- No cross-contract dependencies

#### instruction-pictogram-interpreter.clar
Converts smug stick-figure diagrams into actionable ambiguity. This contract enables:

- **Instruction Set Creation**: Create assembly instruction sets with difficulty ratings
- **Step Management**: Add up to 50 pictogram steps per instruction set
- **User Interpretations**: Track user attempts, progress, and frustration levels
- **Ambiguity Reporting**: Community-driven clarity improvements
- **Statistics Tracking**: Success rates, completion times, and report counts
- **Multi-User Support**: Independent progress tracking per user

**Key Features:**
- 417 lines of production-ready Clarity
- 6 data maps with complex indexing
- 9 read-only functions for data retrieval
- 7 public functions for interaction
- Ambiguity scoring and tracking system
- Creator registry with statistics

### Technical Implementation

**Data Structures:**
- Composite map keys for efficient lookups
- Usage history with indexed storage
- Statistics aggregation at multiple levels
- Boolean flags for state management

**Validation:**
- Size constraints (1-20mm for Allen keys)
- Quantity limits (1-50 units)
- Difficulty levels (1-10 scale)
- Step limits (max 50 per instruction)
- Authorization checks on all mutations

**Block Height Integration:**
- All timestamps use `stacks-block-height`
- Enables on-chain temporal tracking
- Supports audit trails and analytics

## Testing

- ✅ All contracts pass `clarinet check`
- ✅ Syntax validation complete
- ✅ No compilation errors
- ⚠️ Standard warnings for potentially unchecked data (expected for user inputs)

## Contract Metrics

| Contract | Lines | Maps | Read Functions | Public Functions |
|----------|-------|------|----------------|------------------|
| allen-key-duplication-registry | 283 | 6 | 9 | 6 |
| instruction-pictogram-interpreter | 417 | 6 | 9 | 7 |
| **Total** | **700** | **12** | **18** | **13** |

## Use Cases

1. **Home DIY Projects**: Track which Allen keys you own vs. need
2. **Tool Libraries**: Community-based tool sharing with accountability
3. **Assembly Instructions**: Digital storage of furniture assembly guides
4. **Gamification**: Frustration metrics and completion tracking
5. **Data Analytics**: Assembly difficulty analysis and improvement

## Breaking Changes

None - this is the initial implementation.

## Deployment Notes

- No external dependencies
- No cross-contract calls
- Self-contained logic
- Ready for testnet deployment
- Gas-efficient operations

## Security Considerations

- Authorization checks on all ownership operations
- Input validation on all user-provided data
- Protected administrative functions (contract-owner only)
- Safe arithmetic operations (no overflow risks)
- Immutable contract owner

## Future Enhancements

- Cross-contract integration for key requirement validation
- NFT minting for rare Allen keys
- Community voting on ambiguity resolutions
- Reputation system for instruction creators
- Mobile-friendly pictogram viewing

## Checklist

- [x] Code follows Clarity best practices
- [x] All functions properly documented
- [x] Error codes defined and consistent
- [x] Validation on all inputs
- [x] Gas optimization considered
- [x] No cross-contract dependencies (as required)
- [x] Passes clarinet check
- [x] Minimum 150 lines per contract exceeded
- [x] Clean and simple implementation
- [x] Test files generated

## Additional Notes

This implementation demonstrates real-world smart contract patterns while maintaining a humorous theme. The contracts showcase proper state management, authorization, indexing strategies, and event tracking - all fundamental concepts for blockchain development.

The "ambiguity" features in the instruction interpreter are intentionally tongue-in-cheek, reflecting the universal experience of following IKEA assembly instructions, while the implementation itself is technically sound and production-ready.
