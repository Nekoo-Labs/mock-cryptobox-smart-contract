# 🔗 Frontend Integration Guide

This guide explains how to integrate the CryptoBox smart contracts with the Next.js frontend.

## 📋 Prerequisites

1. Contracts deployed to Base Sepolia (or your target network)
2. Contract addresses from deployment
3. Frontend setup with Wagmi + RainbowKit

## 🚀 Quick Start

### Step 1: Export ABIs

Run the export script to copy ABIs to the frontend:

```bash
./export-abis.sh
```

This will create:
- `../cryptobox-fe/src/abi/LPRewardNFT.json`
- `../cryptobox-fe/src/abi/MysteryBox.json`

### Step 2: Create Contract Addresses File

Create `src/lib/addresses.ts` in your frontend:

```typescript
export const CONTRACTS = {
  baseSepolia: {
    lpRewardNFT: "0x...", // Replace with deployed address
    mysteryBox: "0x...",  // Replace with deployed address
  },
} as const;

export const CHAIN_ID = 84532; // Base Sepolia
```

### Step 3: Import ABIs

Create `src/abi/index.ts`:

```typescript
import LPRewardNFTABI from "./LPRewardNFT.json";
import MysteryBoxABI from "./MysteryBox.json";

export { LPRewardNFTABI, MysteryBoxABI };
```

## 🎮 Contract Interactions

### Opening a Mystery Box

```typescript
import { useWriteContract, useWaitForTransactionReceipt } from "wagmi";
import { parseEther } from "viem";
import { MysteryBoxABI } from "@/abi";
import { CONTRACTS } from "@/lib/addresses";

export function useOpenBox() {
  const { writeContract, data: hash, isPending } = useWriteContract();
  const { isLoading: isConfirming, isSuccess } = useWaitForTransactionReceipt({
    hash,
  });

  const openBox = (boxType: number) => {
    writeContract({
      address: CONTRACTS.baseSepolia.mysteryBox,
      abi: MysteryBoxABI,
      functionName: "openBox",
      args: [boxType],
      value: parseEther("3.2"),
    });
  };

  return {
    openBox,
    isPending,
    isConfirming,
    isSuccess,
    hash,
  };
}
```

### Reading User's NFTs

```typescript
import { useReadContract } from "wagmi";
import { LPRewardNFTABI } from "@/abi";
import { CONTRACTS } from "@/lib/addresses";
import { useAccount } from "wagmi";

export function useUserNFTs() {
  const { address } = useAccount();

  const { data: tokenIds, isLoading } = useReadContract({
    address: CONTRACTS.baseSepolia.lpRewardNFT,
    abi: LPRewardNFTABI,
    functionName: "tokensOfOwner",
    args: [address],
    query: {
      enabled: !!address,
    },
  });

  return { tokenIds, isLoading };
}
```

### Getting NFT Metadata

```typescript
import { useReadContract } from "wagmi";
import { LPRewardNFTABI } from "@/abi";
import { CONTRACTS } from "@/lib/addresses";

export function useNFTMetadata(tokenId: bigint) {
  const { data: metadata, isLoading } = useReadContract({
    address: CONTRACTS.baseSepolia.lpRewardNFT,
    abi: LPRewardNFTABI,
    functionName: "getMetadata",
    args: [tokenId],
    query: {
      enabled: !!tokenId,
    },
  });

  return { metadata, isLoading };
}
```

### Getting Box Configuration

```typescript
import { useReadContract } from "wagmi";
import { MysteryBoxABI } from "@/abi";
import { CONTRACTS } from "@/lib/addresses";

export function useBoxConfig(boxType: number) {
  const { data: config, isLoading } = useReadContract({
    address: CONTRACTS.baseSepolia.mysteryBox,
    abi: MysteryBoxABI,
    functionName: "getBoxConfig",
    args: [boxType],
  });

  return { config, isLoading };
}
```

### Listening to Box Opening Events

```typescript
import { useWatchContractEvent } from "wagmi";
import { MysteryBoxABI } from "@/abi";
import { CONTRACTS } from "@/lib/addresses";

export function useBoxOpenedEvents(onBoxOpened: (event: any) => void) {
  useWatchContractEvent({
    address: CONTRACTS.baseSepolia.mysteryBox,
    abi: MysteryBoxABI,
    eventName: "BoxOpened",
    onLogs(logs) {
      logs.forEach((log) => {
        onBoxOpened(log.args);
      });
    },
  });
}
```

## 🎨 Complete Component Example

```typescript
"use client";

import { useState } from "react";
import { useOpenBox } from "@/hooks/useOpenBox";
import { useUserNFTs } from "@/hooks/useUserNFTs";
import { useAccount } from "wagmi";
import { Button } from "@/components/ui/button";

export function MysteryBoxComponent() {
  const { address, isConnected } = useAccount();
  const { openBox, isPending, isConfirming, isSuccess } = useOpenBox();
  const { tokenIds, isLoading: isLoadingNFTs } = useUserNFTs();
  const [selectedBox, setSelectedBox] = useState(0); // 0 = Rare, 1 = Epic, 2 = Legendary

  const handleOpenBox = () => {
    openBox(selectedBox);
  };

  if (!isConnected) {
    return <div>Please connect your wallet</div>;
  }

  return (
    <div className="space-y-4">
      <div className="flex gap-4">
        <Button
          onClick={() => setSelectedBox(0)}
          variant={selectedBox === 0 ? "default" : "outline"}
        >
          Rare Box
        </Button>
        <Button
          onClick={() => setSelectedBox(1)}
          variant={selectedBox === 1 ? "default" : "outline"}
        >
          Epic Box
        </Button>
        <Button
          onClick={() => setSelectedBox(2)}
          variant={selectedBox === 2 ? "default" : "outline"}
        >
          Legendary Box
        </Button>
      </div>

      <Button
        onClick={handleOpenBox}
        disabled={isPending || isConfirming}
        className="w-full"
      >
        {isPending
          ? "Confirm in wallet..."
          : isConfirming
            ? "Opening box..."
            : "Open Box (3.2 ETH)"}
      </Button>

      {isSuccess && (
        <div className="p-4 bg-green-500/10 border border-green-500 rounded-lg">
          Box opened successfully! Check your inventory.
        </div>
      )}

      <div className="mt-8">
        <h3 className="text-xl font-bold mb-4">Your NFTs</h3>
        {isLoadingNFTs ? (
          <div>Loading...</div>
        ) : (
          <div className="grid grid-cols-3 gap-4">
            {tokenIds?.map((tokenId) => (
              <NFTCard key={tokenId.toString()} tokenId={tokenId} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

function NFTCard({ tokenId }: { tokenId: bigint }) {
  const { metadata } = useNFTMetadata(tokenId);

  if (!metadata) return <div>Loading...</div>;

  const rarityColors = {
    0: "text-gray-400", // Common
    1: "text-cyan-400", // Rare
    2: "text-purple-400", // Epic
    3: "text-yellow-400", // Legendary
  };

  return (
    <div className="border rounded-lg p-4">
      <div className={`font-bold ${rarityColors[metadata.rarity]}`}>
        {["Common", "Rare", "Epic", "Legendary"][metadata.rarity]}
      </div>
      <div className="text-sm">Value: {formatEther(metadata.value)} ETH</div>
    </div>
  );
}
```

## 📊 Contract Types

### Box Types (Enum)

```typescript
enum BoxType {
  Rare = 0,
  Epic = 1,
  Legendary = 2,
}
```

### Rarity Types (Enum)

```typescript
enum Rarity {
  Common = 0,
  Rare = 1,
  Epic = 2,
  Legendary = 3,
}
```

### NFT Metadata Structure

```typescript
interface NFTMetadata {
  rarity: number; // 0-3
  value: bigint; // in wei
  mintedAt: bigint; // timestamp
}
```

### Box Configuration Structure

```typescript
interface BoxConfig {
  price: bigint; // in wei
  isActive: boolean;
  totalOpened: bigint;
}
```

## 🔄 Transaction Flow

### Opening a Box

1. User selects box type
2. Frontend calls `openBox(boxType)` with 3.2 ETH
3. Contract generates random rarity
4. Contract mints NFT to user
5. Frontend listens for `BoxOpened` event
6. Display success message with NFT details

### Viewing Inventory

1. Frontend calls `tokensOfOwner(userAddress)`
2. For each token ID, call `getMetadata(tokenId)`
3. Display NFTs with rarity and value

## 🎯 Best Practices

### 1. Error Handling

```typescript
import { useOpenBox } from "@/hooks/useOpenBox";
import { toast } from "sonner";

export function BoxOpener() {
  const { openBox, error } = useOpenBox();

  const handleOpen = async () => {
    try {
      await openBox(0);
      toast.success("Box opened successfully!");
    } catch (err) {
      if (err.message.includes("InsufficientPayment")) {
        toast.error("Insufficient payment");
      } else if (err.message.includes("BoxNotActive")) {
        toast.error("This box is not available");
      } else {
        toast.error("Failed to open box");
      }
    }
  };

  return <Button onClick={handleOpen}>Open Box</Button>;
}
```

### 2. Loading States

```typescript
export function BoxOpener() {
  const { openBox, isPending, isConfirming, isSuccess } = useOpenBox();

  return (
    <Button disabled={isPending || isConfirming}>
      {isPending && "Confirm in wallet..."}
      {isConfirming && "Opening box..."}
      {isSuccess && "Success!"}
      {!isPending && !isConfirming && !isSuccess && "Open Box"}
    </Button>
  );
}
```

### 3. Optimistic Updates

```typescript
import { useQueryClient } from "@tanstack/react-query";

export function useOpenBoxWithOptimistic() {
  const queryClient = useQueryClient();
  const { openBox, isSuccess } = useOpenBox();

  useEffect(() => {
    if (isSuccess) {
      // Invalidate NFT queries to refetch
      queryClient.invalidateQueries({ queryKey: ["userNFTs"] });
    }
  }, [isSuccess, queryClient]);

  return { openBox };
}
```

### 4. Network Validation

```typescript
import { useChainId, useSwitchChain } from "wagmi";
import { CHAIN_ID } from "@/lib/addresses";

export function NetworkGuard({ children }: { children: React.ReactNode }) {
  const chainId = useChainId();
  const { switchChain } = useSwitchChain();

  if (chainId !== CHAIN_ID) {
    return (
      <div>
        <p>Wrong network. Please switch to Base Sepolia.</p>
        <Button onClick={() => switchChain({ chainId: CHAIN_ID })}>
          Switch Network
        </Button>
      </div>
    );
  }

  return <>{children}</>;
}
```

## 🧪 Testing Integration

### Test on Base Sepolia

1. Get testnet ETH from [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-goerli-faucet)
2. Connect wallet to Base Sepolia
3. Open a mystery box
4. Verify NFT appears in inventory
5. Check transaction on [BaseScan Sepolia](https://sepolia.basescan.org/)

### Verify Contract Calls

Use browser console to debug:

```typescript
// Check if contract is accessible
console.log("Mystery Box:", CONTRACTS.baseSepolia.mysteryBox);

// Check user balance
const balance = await publicClient.getBalance({ address: userAddress });
console.log("Balance:", formatEther(balance));

// Check box config
const config = await readContract({
  address: CONTRACTS.baseSepolia.mysteryBox,
  abi: MysteryBoxABI,
  functionName: "getBoxConfig",
  args: [0],
});
console.log("Box config:", config);
```

## 📚 Additional Resources

- [Wagmi Documentation](https://wagmi.sh/)
- [Viem Documentation](https://viem.sh/)
- [Base Network Docs](https://docs.base.org/)
- [Contract README](./CONTRACT_README.md)

## 🆘 Troubleshooting

### "Insufficient Payment" Error

- Ensure you're sending exactly 3.2 ETH
- Check box price with `getBoxConfig(boxType)`

### "BoxNotActive" Error

- Box may be disabled by owner
- Check `isActive` in box configuration

### NFTs Not Showing

- Verify contract addresses are correct
- Check network (must be Base Sepolia)
- Ensure wallet is connected
- Check browser console for errors

### Transaction Failing

- Ensure sufficient ETH balance (3.2 ETH + gas)
- Check gas price settings
- Verify contract is not paused

---

**Need Help?** Check the main [README](./CONTRACT_README.md) or open an issue on GitHub.
