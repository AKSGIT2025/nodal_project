require('dotenv').config();
const express = require('express');
const cors = require('cors');
const Groq = require('groq-sdk');

const app = express();
const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });

app.use(cors());
app.use(express.json());

// --- REAL-TIME DATA STORE (In-Memory) ---
let userData = {
  name: "User",
  income: 0,
  savingsGoal: 0,
  budget: 0, // This will be (Income - Savings Goal)
  spent: 0,
  transactions: []
};

// 1. SETUP ROUTE: Call this when the user finishes the Setup Page in Flutter
// --- REAL AI COACH ROUTE WITH REPORTS & CHARTS ---
app.post('/api/chat', async (req, res) => {
  const { message } = req.body;
  
  // We grab the real-time data from your globalState/userData
  const remaining = userData.budget - userData.spent;

  try {
    const chatCompletion = await groq.chat.completions.create({
      messages: [
        {
          role: "system",
          content: `You are NODAL, an elite financial AI. 
          User Data: Income ₹${userData.income}, Spent ₹${userData.spent}, Remaining ₹${remaining}.
          
          You MUST respond in STRICT JSON format with exactly these three keys:
          1. "reply": A direct, 2-sentence response advising them on their message. Be strict if they can't afford it.
          2. "report": A very short 1-sentence weekly financial health status.
          3. "chartData": An array of objects showing a suggested budget breakdown based on their situation. Must use keys "category" and "value". Example: [{"category": "Savings", "value": 40}, {"category": "Wants", "value": 60}].
          
          Do not include any other text outside the JSON object.`
        },
        { role: "user", content: message }
      ],
      model: "llama-3.3-70b-versatile",
      response_format: { type: "json_object" } // 👈 This forces Groq to give us perfect JSON for your charts!
    });

    // Parse the AI's string into a real JSON object and send it to Flutter
    const aiData = JSON.parse(chatCompletion.choices[0].message.content);
    res.json(aiData);

  } catch (error) {
    console.error('Groq Error:', error);
    res.status(500).json({ 
      reply: "NODAL servers are processing too much data. Try again.",
      report: "Status unknown.",
      chartData: []
    });
  }
});

// 2. TRANSACTION ROUTE: Call this when user adds an expense
app.post('/api/transaction', (req, res) => {
  const { amount, category, title } = req.body;
  
  const newTransaction = {
    id: Date.now(),
    amount: parseFloat(amount),
    category,
    title,
    date: new Date()
  };

  userData.spent += newTransaction.amount;
  userData.transactions.push(newTransaction);

  res.json({ 
    message: "Transaction added!", 
    remainingBudget: userData.budget - userData.spent 
  });
});

// 3. AI COACH ROUTE: Updated to use REAL user data
app.post('/api/chat', async (req, res) => {
  const { message } = req.body;
  const remaining = userData.budget - userData.spent;

  try {
    const chatCompletion = await groq.chat.completions.create({
      messages: [
        {
          role: "system",
          content: `You are NODAL, a savage financial coach for Akshat. 
          DATA: Income ₹${userData.income}, Goal ₹${userData.savingsGoal}, Spent ₹${userData.spent}, Remaining Budget ₹${remaining}.
          Strictly reject any purchase that exceeds the remaining budget. Keep it under 30 words.`
        },
        { role: "user", content: message }
      ],
      model: "llama-3.3-70b-versatile",
    });

    res.json({ reply: chatCompletion.choices[0].message.content });
  } catch (error) {
    res.status(500).json({ error: "AI is sleeping!" });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 NODAL Backend Syncing Real Data on Port ${PORT}`);
});