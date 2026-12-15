import pandas as pd

df = pd.read_json(r'./source_data/events.jsonl', lines=True)

print(df.head())
                  