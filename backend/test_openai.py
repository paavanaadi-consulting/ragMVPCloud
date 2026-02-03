import os
from dotenv import load_dotenv
from openai import OpenAI

load_dotenv()

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# Test embedding
print("Testing OpenAI embeddings...")
response = client.embeddings.create(
    model="text-embedding-3-small",
    input="Hello world"
)
print(f"✓ Embedding generated: {len(response.data[0].embedding)} dimensions")

# Test chat
print("\nTesting OpenAI chat...")
response = client.chat.completions.create(
    model="gpt-3.5-turbo",
    messages=[
        {"role": "user", "content": "Say 'Hello from OpenAI!'"}
    ]
)
print(f"✓ Chat response: {response.choices[0].message.content}")

print("\n✅ OpenAI connection successful!")