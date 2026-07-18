import OpenAI from 'openai';

const openai = new OpenAI({
  apiKey: process.env.GROQ_API_KEY,
  baseURL: 'https://api.groq.com/openai/v1',
});

export async function groqChat(messages, options = {}) {
  const response = await openai.chat.completions.create({
    model: options.model || 'llama-3.1-8b-instant',
    messages,
    temperature: options.temperature ?? 0.1,
    response_format: options.responseFormat ? { type: 'json_object' } : undefined,
    max_tokens: options.maxTokens || 500,
  });

  const content = response.choices[0]?.message?.content;
  if (!content) throw new Error('Empty response from Groq');

  if (options.responseFormat) {
    return JSON.parse(content);
  }
  return content;
}
