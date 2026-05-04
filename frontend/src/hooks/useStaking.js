import { useState, useEffect } from "react";
import { ethers } from "ethers";
import { STAKING_ABI, LST_ABI } from "../abi/contracts";

const STAKING_ADDRESS = import.meta.env.VITE_STAKING_ADDRESS;
const LST_ADDRESS = import.meta.env.VITE_LST_ADDRESS;

export function useStaking() {
  const [provider, setProvider] = useState(null);
  const [signer, setSigner] = useState(null);
  const [account, setAccount] = useState(null);

  const [staking, setStaking] = useState(null);
  const [lst, setLst] = useState(null);

  const [ethBalance, setEthBalance] = useState("0");
  const [lstBalance, setLstBalance] = useState("0");
  const [exchangeRate, setExchangeRate] = useState("1");

  const [loading, setLoading] = useState(false);

  // ─── Connect Wallet ─────────────────────────────
  const connect = async () => {
    if (!window.ethereum) {
      alert("Install MetaMask");
      return;
    }

    const prov = new ethers.BrowserProvider(window.ethereum);
    const accounts = await prov.send("eth_requestAccounts", []);
    const signer = await prov.getSigner();

    setProvider(prov);
    setSigner(signer);
    setAccount(accounts[0]);

    setStaking(new ethers.Contract(STAKING_ADDRESS, STAKING_ABI, signer));
    setLst(new ethers.Contract(LST_ADDRESS, LST_ABI, signer));
  };

  const disconnect = () => {
    setAccount(null);
    setProvider(null);
    setSigner(null);
    setStaking(null);
    setLst(null);
  };

  // ─── Fetch Data ─────────────────────────────
  const fetchData = async () => {
    if (!account || !staking || !lst || !provider) return;

    try {
      const eth = await provider.getBalance(account);
      const lstBal = await lst.balanceOf(account);
      const rate = await staking.exchangeRate();

      setEthBalance(ethers.formatEther(eth));
      setLstBalance(ethers.formatEther(lstBal));
      setExchangeRate(ethers.formatEther(rate));
    } catch (err) {
      console.log(err);
    }
  };

  // ─── Auto refresh ───────────────────────────
  useEffect(() => {
    fetchData();
  }, [account, staking]);

  // ─── Stake ──────────────────────────────────
  const stake = async (amount) => {
    if (!staking) return;

    try {
      setLoading(true);
      const tx = await staking.stake({
        value: ethers.parseEther(amount),
      });
      await tx.wait();
      await fetchData();
    } catch (err) {
      console.log(err);
    } finally {
      setLoading(false);
    }
  };

  // ─── Unstake ────────────────────────────────
  const unstake = async (amount) => {
    if (!staking) return;

    try {
      setLoading(true);
      const tx = await staking.unstake(
        ethers.parseEther(amount)
      );
      await tx.wait();
      await fetchData();
    } catch (err) {
      console.log(err);
    } finally {
      setLoading(false);
    }
  };

  return {
    account,
    connect,
    disconnect,
    ethBalance,
    lstBalance,
    exchangeRate,
    stake,
    unstake,
    loading,
  };
}