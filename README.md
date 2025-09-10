# Web3Space

## 🚀 Hackathon Entry

**Web3Space** showcases on-chain, autonomous commerce with **x402pay + CDP Wallet**, integrated into an **MCP Server**.

---

## ✨ Overview
- **Pay-per-use access** to premium CryptoTwitter.Space reports  
- **Auto revenue split** (Host 50%, Curator 30%, Platform 20%)  
- **MCP integration** for programmatic querying & payments  
- Future-ready for **AI agent autonomy**

 <img width="494" height="217" alt="image" src="https://github.com/user-attachments/assets/fc9ab240-739c-4663-b5a6-72bb28b1db2f" />
---

## 💡 Problem
Traders miss alpha in noisy markets.  
Curators/hosts lack incentives to structure & share info.  
**Web3Space** fixes this with **monetized reports + automated payouts** → foundation of *InfoFi*.  

---

## ⚙️ Use Case
Trader asks: *“What’s going on with Bitcoin?”*  
MCP Server returns timestamped, curated reports:  
- Quotes, summaries, sentiment, links  
- Pay small fee → instant revenue split  

---

## 🌟 Features
- Pay-per-view monetization (x402pay)  
- Automated payout splitting (CDP Wallet)  
- Composable payment/distribution logic  
- Structured interaction via MCP  
<img width="460" height="203" alt="image" src="https://github.com/user-attachments/assets/d7ae81c0-e022-4081-8596-64f86d502fe7" />

---

## 🛠️ Tech Stack
- **x402pay**, **CDP Wallet**  
- **Express.js**, **TypeScript/Node.js**  
- **MCP Server + viem**  

---

## 💰 On-Chain Proof
- [Payment Tx](https://sepolia.basescan.org/tx/0x8eb9edbcf419afedd02425bc362c80360fc41b2166abb990198bb6d362cf4c88#eventlog)  
- [Revenue Split Tx](https://sepolia.basescan.org/tx/0x054e06160ef82508898b3fb4521f28828c5e5125e1c4fec8e6078cad24fec0bf#eventlog)  

---

## ⚙️ Setup
```bash
git clone https://github.com/benschiller/cts-x402-mcp.git
cd cts-x402-mcp
npm install
cp .env.example .env   # add keys + addresses
npm run start:express
```
