require('dotenv').config();
const express = require('express');
const cors = require('cors');
const Groq = require('groq-sdk');

// This is the line your server was missing!
const app = express(); 
const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });

app.use(cors());
app.use(express.json());

// --- REAL-TIME DATA STORE (In-Memory) ---
let userData = {
  name: "User",
  income: 0,
  savingsGoal: 0,
  budget: 0, 
  spent: 0,
  transactions: []
};

// 1. SETUP ROUTE
app.post('/api/setup', (req, res) => {
  const { name, income, savingsGoal } = req.body;
  userData.name = name;
  userData.income = parseFloat(income);
  userData.savingsGoal = parseFloat(savingsGoal);
  userData.budget = userData.income - userData.savingsGoal;
  userData.spent = 0;
  userData.transactions = [];
  res.json({ message: "Setup synced!", budget: userData.budget });
});

// 2. TRANSACTION ROUTE
app.post('/api/transaction', (req, res) => {
  const { amount, category, title } = req.body;
  userData.spent += parseFloat(amount);
  res.json({ message: "Transaction added!", remainingBudget: userData.budget - userData.spent });
});

// 3. REAL AI COACH ROUTE (With JSON for Pie Charts!)
app.post('/api/chat', async (req, res) => {
  const { message } = req.body;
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
      response_format: { type: "json_object" } // Forces the JSON format your friend built!
    });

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

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 NODAL Backend Running on Port ${PORT}`);
});