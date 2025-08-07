"use client";

import { useState } from "react";
import type { NextPage } from "next";
import { useAccount } from "wagmi";
import { Address, IntegerInput } from "~~/components/scaffold-eth";
import { useScaffoldReadContract, useScaffoldWriteContract } from "~~/hooks/scaffold-eth";

function KingOfTheHillInfo() {
  const { data } = useScaffoldReadContract({
    contractName: "YourContract",
    functionName: "getTopDonator",
  });
  if (!data) {
    return <div className="text-center text-gray-500">No king yet.</div>;
  }
  const [topDonator, topDonation] = data as [string, bigint];
  if (topDonator === "0x0000000000000000000000000000000000000000" || topDonation === 0n) {
    return <div className="text-center text-gray-500">No king yet.</div>;
  }
  return (
    <div className="flex flex-col items-center gap-2">
      <Address address={topDonator} />
      <span className="text-sm text-gray-500">with {Number(topDonation) / 1e18} ETH donated</span>
    </div>
  );
}

function AllDonatorsList() {
  const { data: donators } = useScaffoldReadContract({
    contractName: "YourContract",
    functionName: "getDonators",
  });
  if (!donators || (Array.isArray(donators) && donators.length === 0)) {
    return <div className="text-center text-gray-500">No donators yet.</div>;
  }
  return (
    <ul className="flex flex-col gap-2 items-center">
      {(donators as string[]).map(addr => (
        <li key={addr} className="flex items-center gap-2">
          <Address address={addr} />
        </li>
      ))}
    </ul>
  );
}

function YourDonationInfo() {
  const { address } = useAccount();
  // Always pass a tuple of [string | undefined]
  const args: [string | undefined] = [address];
  const { data: donation } = useScaffoldReadContract({
    contractName: "YourContract",
    functionName: "getUserDonation",
    args,
  });
  if (!address) {
    return <div className="text-center text-gray-500">Connect your wallet to see your donation.</div>;
  }
  if (!donation || donation === 0n) {
    return <div className="text-center text-gray-500">You have not donated yet.</div>;
  }
  return (
    <div className="flex flex-col items-center gap-2">
      <span className="text-lg font-mono">{Number(donation) / 1e18} ETH</span>
    </div>
  );
}

const Home: NextPage = () => {
  const { writeContractAsync: writeYourContractAsync } = useScaffoldWriteContract({ contractName: "YourContract" });
  const [txValue, setTxValue] = useState<string | bigint>("");

  return (
    <>
      <div className="flex items-center flex-col grow pt-10">
        <div className="px-5">
          <h1 className="text-center">
            <span className="block text-2xl mb-2">Welcome to</span>
            <span className="block text-4xl font-bold">KINF OF THE HILL</span>
          </h1>
          <div className="mt-8 flex flex-col items-center gap-8">
            <div className="w-full max-w-md bg-base-200 rounded-xl p-6 shadow">
              <h2 className="text-xl font-semibold mb-2 text-center">KING OF THE HILL</h2>
              <KingOfTheHillInfo />
            </div>
            <div className="w-full max-w-md bg-base-200 rounded-xl p-6 shadow">
              <h2 className="text-xl font-semibold mb-2 text-center">ALL DONATORS</h2>
              <AllDonatorsList />
            </div>
            <div className="w-full max-w-md bg-base-200 rounded-xl p-6 shadow">
              <h2 className="text-xl font-semibold mb-2 text-center">YOUR DONATION</h2>
              <YourDonationInfo />
            </div>

            <div className="flex mt-20">
              <IntegerInput
                value={txValue.toString()}
                onChange={updatedTxValue => {
                  setTxValue(updatedTxValue);
                }}
                placeholder="value (wei)"
              />
              <button
                className="btn btn-primary ml-4"
                onClick={async () => {
                  if (!txValue || txValue === "0" || txValue === 0n) return;
                  try {
                    await writeYourContractAsync({
                      functionName: "donate",
                      args: undefined,
                      value: BigInt(txValue),
                    });
                    setTxValue("");
                  } catch (error) {
                    // Optionally handle error
                    console.error(error);
                  }
                }}
              >
                Donate
              </button>
            </div>
          </div>
        </div>
      </div>
    </>
  );
};

export default Home;
