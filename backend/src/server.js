import http from 'http';
import express from 'express';
import multer from 'multer';
import { WebSocketServer } from 'ws';
import 'dotenv/config';
import OpenAI from 'openai';
import fs from 'fs';

const app = express();
const server = http.createServer(app);
const wss = new WebSocketServer({ server });
const upload = multer({ dest: '/tmp/decipher-uploads/' });

const openai = new OpenAI({
  apiKey: process.env.GROQ_API_KEY,
  baseURL: 'https://api.groq.com/openai/v1',
});

app.post('/transcribe', upload.single('audio'), async (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: 'No audio file provided' });
  }

  try {
    const transcription = await openai.audio.transcriptions.create({
      model: 'whisper-large-v3-turbo',
      file: fs.createReadStream(req.file.path),
    });
    fs.unlinkSync(req.file.path);
    res.json({ text: transcription.text });
  } catch (err) {
    console.error('Transcription error:', err.message);
    try { fs.unlinkSync(req.file.path); } catch {}
    res.status(500).json({ error: err.message });
  }
});

app.get('/', (req, res) => res.send('Decipher backend running'));

wss.on('connection', (ws) => {
  console.log('WebSocket client connected');
  ws.on('close', () => console.log('WebSocket client disconnected'));
});

const PORT = process.env.PORT || 3001;
server.listen(PORT, () => {
  console.log(`Decipher backend running on port ${PORT}`);
  console.log(`POST /transcribe for audio transcription`);
});
