import { groqChat } from './groq.js';
import { searchWeb } from './search.js';

const EXTRACT_SYSTEM = `You are a real-time debate fact-checker. Given a statement, extract factual claims that can be verified as true or false. Ignore opinions, rhetorical questions, and personal anecdotes.

For each claim, decide if you can judge it from your training data with high confidence.
- If confident, set verdict to "true" or "false".
- If uncertain, set verdict to null (it will be searched).

Return JSON: { "claims": [{ "claim": string, "verdict": "true"|"false"|null, "confidence": "high"|"low" }] }`;

const JUDGE_SYSTEM = `You are a debate fact-checker. Given a claim and web search results, determine if the claim is true, false, or unverifiable.

Return JSON: { "verdict": "true"|"false"|"unverifiable", "explanation": "Brief explanation of the verdict" }`;

export async function extractAndJudgeClaims(statement) {
  const extraction = await groqChat([
    { role: 'system', content: EXTRACT_SYSTEM },
    { role: 'user', content: `Statement: "${statement}"` },
  ], { responseFormat: true, maxTokens: 300 });

  const claims = extraction.claims || [];
  if (claims.length === 0) return [];

  const results = [];

  for (const c of claims) {
    if (c.verdict && c.confidence === 'high') {
      results.push({
        claim: c.claim,
        verdict: c.verdict,
        explanation: 'Verified from knowledge base.',
      });
    } else {
      try {
        const searchResults = await searchWeb(c.claim);
        const context = searchResults.length > 0
          ? searchResults.map(r => `- ${r.title}: ${r.snippet}`).join('\n')
          : 'No relevant search results found.';

        const judgment = await groqChat([
          { role: 'system', content: JUDGE_SYSTEM },
          { role: 'user', content: `Claim: "${c.claim}"\n\nSearch Results:\n${context}` },
        ], { responseFormat: true, maxTokens: 200 });

        results.push({
          claim: c.claim,
          verdict: judgment.verdict || 'unverifiable',
          explanation: judgment.explanation || '',
        });
      } catch (err) {
        console.error('Error judging claim:', err.message);
        results.push({
          claim: c.claim,
          verdict: 'unverifiable',
          explanation: 'Error during fact-checking.',
        });
      }
    }
  }

  return results;
}
