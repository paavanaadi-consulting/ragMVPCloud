import React, { useState } from 'react';
import './App.css';

function App() {
  const [query, setQuery] = useState('');
  const [response, setResponse] = useState(null);
  const [loading, setLoading] = useState(false);

  const handleQuery = async (e) => {
    e.preventDefault();
    setLoading(true);
    
    try {
      // TODO: Replace with actual API endpoint
      const res = await fetch('/api/v1/query', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ query }),
      });
      
      const data = await res.json();
      setResponse(data);
    } catch (error) {
      console.error('Error querying:', error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="App">
      <header className="App-header">
        <h1>RAG MVP</h1>
        <p>Retrieval-Augmented Generation System</p>
      </header>
      
      <main className="App-main">
        <form onSubmit={handleQuery} className="query-form">
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Ask a question..."
            className="query-input"
            disabled={loading}
          />
          <button type="submit" disabled={loading} className="query-button">
            {loading ? 'Searching...' : 'Search'}
          </button>
        </form>
        
        {response && (
          <div className="response-container">
            <h2>Answer:</h2>
            <p>{response.answer}</p>
            
            {response.sources && response.sources.length > 0 && (
              <div className="sources">
                <h3>Sources:</h3>
                <ul>
                  {response.sources.map((source, idx) => (
                    <li key={idx}>
                      {source.document} (Page {source.page}) - Score: {source.score}
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </div>
        )}
      </main>
    </div>
  );
}

export default App;
