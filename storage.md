# GAS optimaztion

the top level variables are storage.
they equip sequential slot of each variable.

like

```solidity
contract Test{
    uint256 var1;
    uint256 var2;
}
```

here var1 is slot 1.
and var2 is slot 2.

can be retreive via `cast storage <contract_address> <slot>`

even private variable can be retreived via slot index.
