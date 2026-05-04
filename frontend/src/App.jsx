import { useState } from "react";
import { useStaking } from "./hooks/useStaking";

export default function App() {
  const {
    account,
    connect,
    disconnect,
    ethBalance,
    lstBalance,
    exchangeRate,
    stake,
    unstake,
    loading,
  } = useStaking();

  const [stakeAmount, setStakeAmount] = useState("");
  const [unstakeAmount, setUnstakeAmount] = useState("");

  return (
    <div style={styles.container}>
      <h2 style={styles.title}>Liquid Staking</h2>

      {!account ? (
        <button style={styles.connectBtn} onClick={connect}>
          Connect Wallet
        </button>
      ) : (
        <>
          <div style={styles.card}>
            <p>
              <b>Account:</b> {account.slice(0, 6)}...{account.slice(-4)}
            </p>
            <button style={styles.disconnectBtn} onClick={disconnect}>
              Disconnect
            </button>
          </div>

          <div style={styles.card}>
            <h4>Balances</h4>
            <p>ETH: {Number(ethBalance || 0).toFixed(4)}</p>
            <p>LST: {Number(lstBalance || 0).toFixed(4)}</p>
            <p>Rate: {Number(exchangeRate || 0).toFixed(4)} ETH/LST</p>
          </div>

          <div style={styles.card}>
            <h4>Stake ETH</h4>
            <div style={styles.row}>
              <input
                style={styles.input}
                placeholder="0.01"
                value={stakeAmount}
                onChange={(e) => setStakeAmount(e.target.value)}
              />
              <button
                style={styles.stakeBtn}
                onClick={() => {
                  if (stakeAmount) stake(stakeAmount);
                  setStakeAmount("");
                }}
                disabled={loading}
              >
                Stake
              </button>
            </div>
          </div>

          <div style={styles.card}>
            <h4>Unstake LST</h4>
            <div style={styles.row}>
              <input
                style={styles.input}
                placeholder="0.01"
                value={unstakeAmount}
                onChange={(e) => setUnstakeAmount(e.target.value)}
              />
              <button
                style={styles.unstakeBtn}
                onClick={() => {
                  if (unstakeAmount) unstake(unstakeAmount);
                  setUnstakeAmount("");
                }}
                disabled={loading}
              >
                Unstake
              </button>
            </div>
          </div>
        </>
      )}
    </div>
  );
}

const styles = {
  container: {
    maxWidth: "420px",
    margin: "40px auto",
    padding: "20px",
    fontFamily: "sans-serif",
    background: "#111",
    color: "white",
    borderRadius: "10px",
  },

  title: {
    textAlign: "center",
    marginBottom: "20px",
  },

  card: {
    background: "#1a1a1a",
    padding: "15px",
    borderRadius: "8px",
    marginBottom: "15px",
  },

  row: {
    display: "flex",
    gap: "10px",
  },

  input: {
    flex: 1,
    padding: "8px",
    borderRadius: "6px",
    border: "1px solid #333",
    background: "#222",
    color: "white",
  },

  stakeBtn: {
    padding: "8px 12px",
    background: "#4CAF50",
    border: "none",
    borderRadius: "6px",
    color: "white",
    cursor: "pointer",
  },

  unstakeBtn: {
    padding: "8px 12px",
    background: "#e74c3c",
    border: "none",
    borderRadius: "6px",
    color: "white",
    cursor: "pointer",
  },

  connectBtn: {
    width: "100%",
    padding: "10px",
    background: "#3498db",
    border: "none",
    borderRadius: "6px",
    color: "white",
    cursor: "pointer",
  },

  disconnectBtn: {
    marginTop: "10px",
    padding: "6px 10px",
    background: "#555",
    border: "none",
    borderRadius: "6px",
    color: "white",
    cursor: "pointer",
  },
};