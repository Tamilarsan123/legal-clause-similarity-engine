<div align="center">

# ClauseLens

**Legal clause similarity search and side-by-side contract comparison**

**Live application** · <https://clauselens.eloquentspool17.chatgpt.site/>

[Try an example](#try-it-in-one-minute) · [Run locally](#run-locally) · [Train the models](#train-the-models) · [Docker](#docker-deployment) · [API](#http-api)

</div>

ClauseLens finds contract language related to a clause you paste into the search box. It ranks **21,077 English clauses across 42 categories** using Word2Vec and cosine similarity. You can inspect the full text, compare two clauses, bookmark useful examples, and export your results.

## Try it in one minute

1. Open [Search](https://clauselens.eloquentspool17.chatgpt.site/#search) and choose **Try an example → Confidentiality**.
2. Keep **All clause types** and **Top 5**, then select **Find similar clauses**.
3. Select **Compare** on the first result. Look for the exception at the end of the retrieved clause.

| Default Skip-gram search | Text |
| --- | --- |
| Input | Neither party shall disclose any confidential information to any third party without the prior written consent of the other party. |
| First match · `CL-20786` · **93.95%** | The Parties agree not to disclose each other’s confidential information without prior written consent **unless required or authorised by law or Parliament**. |

The clauses share a confidentiality obligation. The retrieved text also permits disclosure in circumstances the input does not mention.

> [!IMPORTANT]
> The 93.95% score measures similarity between text vectors. It gives no probability that the clauses are legally equivalent. Read the full text and its context before relying on a match. ClauseLens is a research tool and does not provide legal advice.

## Using the workspace

| View | What you can do |
| --- | --- |
| [Search](https://clauselens.eloquentspool17.chatgpt.site/#search) | Enter up to 6,000 characters, filter by type, and request 5, 10, 20, or 50 results. Press **Ctrl + Enter** or **⌘ + Enter** to submit. |
| [Compare](https://clauselens.eloquentspool17.chatgpt.site/#compare) | Compare any two clauses or open a result alongside your query. Review shared terms and the number of words the model recognized. |
| [Saved](https://clauselens.eloquentspool17.chatgpt.site/#saved) | Bookmark up to 500 clauses in the current browser. Copy the original text or download your selection as CSV. |
| [History](https://clauselens.eloquentspool17.chatgpt.site/#history) | Revisit the last 25 searches in this tab, rerun them with the same filters, or clear them. |

**Export CSV** includes the clause ID, type, and text. Search exports also include the raw cosine score. For example, `0.93952050` appears as **93.95%** in the detailed score.

## Run locally

Start with **Python 3.12**. The default app uses only the Python standard library. It includes both trained indexes, the clause text, fonts, and interface in [ClauseLens.py](ClauseLens.py).

```bash
git clone https://github.com/Tamilarsan123/legal-clause-similarity-engine.git
cd legal-clause-similarity-engine
python ClauseLens.py
```

By default, the app opens a browser at [http://127.0.0.1:3000](http://127.0.0.1:3000). If that port is occupied, use the address printed in the terminal. Press **Ctrl + C** to stop the server.

**VS Code on Windows** · Open the cloned folder, select **Terminal → New Terminal**, and run `py -3.12 ClauseLens.py` if `python` is unavailable. On macOS or Linux, use `python3` if that is your interpreter command.

**Without Git** · [Download the Python file](https://github.com/Tamilarsan123/legal-clause-similarity-engine/raw/refs/heads/main/ClauseLens.py) to a folder and run the last command there. GitHub may skip the inline preview because the file is about 31 MiB.

| Command | Purpose |
| --- | --- |
| `python ClauseLens.py` | Search with the bundled Skip-gram model used by the demo. |
| `python ClauseLens.py --retrained` | Use the bundled CBOW model from the example training run. |
| `python ClauseLens.py --port 8501 --no-open` | Choose a port and open the browser yourself. |
| `python ClauseLens.py --help` | View all launch and training options. |

## How retrieval works

1. **Normalize the query.** Decode HTML entities, remove markup and URLs, normalize Unicode and apostrophes, lowercase the text, and extract English words and numbers.
2. **Build a vector.** Look up each recognized token in the 9,062-word vocabulary. Average the 100-dimensional word vectors, then normalize the result. Unknown tokens contribute no vector.
3. **Rank candidates.** Apply the optional type filter and compute cosine similarity against the stored clause vectors. Skip zero-length vectors and return the highest scores.
4. **Review the result.** Inspect the original clause and its category. Highlighting shows shared terms, while ranking uses the embeddings.

For query vector `q` and clause vector `c`, the score is `(q · c) / (‖q‖ × ‖c‖)`. The interface displays the score as a percentage.

**Why wording matters** · In **Compare → Try an example**, changing only “thirty (30) days” to “sixty (60) days” gives **97.67% similarity** with the default model. The notice period still doubles. Averaging word vectors loses word order and can understate the effect of negation, exceptions, amounts, and deadlines.

## Train the models

Training is optional. The training notebook, CSV, and dependency list are embedded in the Python file and extracted on demand.

### Run the full pipeline

Use a writable folder and an internet connection for the first package installation. The launcher supports Python 3.11–3.13 for training and creates an isolated virtual environment.

```bash
python ClauseLens.py --train
python ClauseLens.py --index training/clauses.idx
```

The first command installs the training dependencies and runs every notebook cell. The second opens the app with the newly exported index. A new training run leaves the two bundled models unchanged.

| Generated file in `training/` | Contents |
| --- | --- |
| `legal_docs.csv` | The cleaned corpus, with `clause_text` and `clause_type` columns. |
| `requirements.txt` | NumPy, pandas, SciPy, Gensim, scikit-learn, Matplotlib, IPython kernel, and notebook execution dependencies. |
| `Legal_Clause_Similarity_Engine.ipynb` | Editable notebook for data checks, exploration, training, evaluation, and export. |
| `Example_run.ipynb` | A completed reference run with plots and metrics. |
| `Training_results.ipynb` | Outputs from the latest command-line training run. |
| `legal_similarity_engine.pkl` | The selected Gensim model, embeddings, clause table, and metrics. |
| `clauses.idx` | The portable search index accepted by `--index`. |

<details>
<summary><strong>Run the notebook manually in VS Code</strong></summary>

Install the Python and Jupyter extensions. From the repository root, extract the notebook and create a kernel environment.

```powershell
python ClauseLens.py --prepare-training
python -m venv training/.venv
.\training\.venv\Scripts\python.exe -m pip install -r training/requirements.txt
```

On macOS or Linux, use `training/.venv/bin/python -m pip install -r training/requirements.txt` for the last step.

Open the `training` folder in VS Code, open `Legal_Clause_Similarity_Engine.ipynb`, select the `.venv` interpreter as the notebook kernel, and choose **Run All**. The working directory must contain `legal_docs.csv`. Save the notebook to keep its outputs.

</details>

<details>
<summary><strong>Train on another clause collection</strong></summary>

Prepare a separate directory to protect earlier outputs.

```bash
python ClauseLens.py --prepare-training --training-dir my-training
```

Replace `my-training/legal_docs.csv` with a UTF-8 CSV using the same columns. Include enough examples per category for the training and evaluation splits. These two rows illustrate the format.

```csv
clause_text,clause_type
"Either party may terminate this agreement with written notice.",Termination
"Each party must protect the other party's confidential information.",Confidentiality
```

```bash
python ClauseLens.py --train --training-dir my-training
python ClauseLens.py --index my-training/clauses.idx
```

The launcher preserves existing inputs in the chosen folder and replaces generated training outputs. Keep confidential CSVs, notebooks, and model artifacts out of public commits. Only open pickle files from trusted sources.

</details>

## Evaluation

The training data comes from the cleaned deployment bundle. The original raw CSV is not required. The notebook removes empty token lists and exact duplicate clause texts, then uses a seeded random split.

| Split | Clauses | Use |
| --- | ---: | --- |
| Training · 70% | 14,753 | Learn word vectors and build the evaluation search index. |
| Validation · 15% | 3,162 | Choose CBOW or Skip-gram by mean reciprocal rank at five. |
| Test · 15% | 3,162 | Evaluate the selected model on held-out queries. |

Both Word2Vec configurations use a vector size of 100, window of 5, minimum word count of 2, 30 epochs, 2 workers, and seed 42. Multi-worker training can produce different results across runs. After evaluation, the notebook indexes **all 21,077 clauses** for search.

### Recorded test results

These numbers come from the two included runs. A retrieved clause counts as relevant when its category matches the query’s category.

| Model | Precision@5 | Recall@5 | F1@5 | MRR@5 | Hit rate@5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Skip-gram · default run | 83.94% | 1.09% | 2.09% | 0.9021 | 94.43% |
| CBOW · example rerun | 83.26% | 1.06% | 2.04% | 0.8999 | 94.31% |

For the default run, **94.43%** of test queries had at least one same-category result among the first five. Precision measures the share of those five results with the right label. Recall is low because five results cover only a small fraction of all clauses in a category. F1 combines precision and recall. Mean reciprocal rank (MRR) rewards finding the first relevant result early. These metrics measure category retrieval and cannot establish legal equivalence.

## Docker deployment

The [Dockerfile](Dockerfile) runs the default model with Flask and Gunicorn under a non-root user. Docker installs its own dependencies. No external model download, database, or API key is required.

```bash
docker build -t clauselens .
docker run --rm -p 127.0.0.1:8080:8080 clauselens
```

Open [http://127.0.0.1:8080](http://127.0.0.1:8080). The container exposes a [health check](http://127.0.0.1:8080/health) that returns the model name, clause count, and status.

**Railway** · Create a project from this GitHub repository, select `main`, and let Railway detect the root Dockerfile. Keep the Dockerfile start command, set the health check path to `/health`, and generate a domain under **Settings → Networking**. Gunicorn listens on the platform’s `PORT` or defaults to `8080`.

The [live demo](https://clauselens.eloquentspool17.chatgpt.site/) is a separate browser-based deployment on ChatGPT Sites. It uses the same Skip-gram vectors. Changes pushed to GitHub do not automatically update that site.

## HTTP API

The Python and Docker servers accept JSON at `POST /api`. Send `Content-Type: application/json` and `X-ClauseLens: 1`. The hosted browser demo runs searches on the device and does not expose this endpoint.

With the local server running on port 3000, open a second terminal, start the Python interpreter with `python`, and paste this example.

```python
import json
from urllib.request import Request, urlopen

payload = {
    "action": "search",
    "query": "The agreement may be terminated by either party.",
    "type": "Termination",
    "count": 5,
}
request = Request(
    "http://127.0.0.1:3000/api",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json", "X-ClauseLens": "1"},
)
with urlopen(request, timeout=15) as response:
    result = json.load(response)

best = result["rows"][0]
print(f"CL-{best['id']:05d} · {best['score']:.2%} · {best['text']}")
```

The default index returns this first match.

```text
CL-17525 · 91.70% · (a) This Agreement may be terminated:
```

| Action | Fields | Response |
| --- | --- | --- |
| `search` | `query`, optional raw `type` label and `count` of 5, 10, 20, or 50 | Ranked `rows`, token `coverage`, and number `searched`. |
| `compare` | `query` and `other` | Cosine `score` and token coverage for both texts. |
| `saved` | `ids`, an array of up to 500 one-based numeric IDs | Matching rows from the current index. |

Use the exact type returned in a result, such as `Termination` or `payment_terms`. Omit `type` to search the full collection. IDs refer to positions in a specific index and may change after retraining.

## Privacy and troubleshooting

The demo downloads the index and processes queries in your browser. The local server binds to `127.0.0.1` by default. A remotely hosted Docker instance receives the text you submit. The bundled app has no user authentication. Use sample text on public servers and review access controls before handling confidential material.

| Symptom | What to check |
| --- | --- |
| GitHub cannot display the Python file | Download the raw file or clone the repository. The trained indexes account for most of its size. |
| The browser did not open | Copy the terminal URL or run `python ClauseLens.py --port 8501 --no-open`. |
| No words matched the vocabulary | Try a longer English clause with recognizable contract terms. Check the recognized word count. |
| Training cannot find the dataset | Run `--prepare-training` and open the notebook from the directory containing `legal_docs.csv`. |
| The new model is missing | Wait for the final export cell, then pass `clauses.idx` to `--index`. The launcher does not load `.pkl` files. |

For a reproducible bug report, [open an issue](https://github.com/Tamilarsan123/legal-clause-similarity-engine/issues) with the Python version, launch command, and a non-sensitive example.

## Project and data rights

The repository does not currently specify a software license. Check the rights to the code and clause collection before redistributing either. The app links to the Inter and Source Serif 4 font licenses in **Model & training**.

**Maintainer** · [Tamilarsan123](https://github.com/Tamilarsan123)
