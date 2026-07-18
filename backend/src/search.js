export async function searchWeb(query) {
  try {
    const q = encodeURIComponent(query);
    const url = `https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=${q}&format=json&srlimit=5&srprop=snippet`;

    const res = await fetch(url, {
      headers: { 'User-Agent': 'Decipher/1.0 (debate fact-checker)' },
    });
    const data = await res.json();

    const results = (data?.query?.search || []).map(r => ({
      title: r.title,
      snippet: r.snippet.replace(/<[^>]*>/g, ''),
      url: `https://en.wikipedia.org/wiki/${encodeURIComponent(r.title.replace(/ /g, '_'))}`,
    }));

    return results;
  } catch (err) {
    console.error('Search error:', err.message);
    return [];
  }
}
