# Week 11 - Agentic GraphRAG Project Summary

This repository documents the **Week 11** guided lab work from the **AI Engineer Essentials** course by **Zuu Crew**.

The project focuses on **Agentic GraphRAG** using a drug-interaction knowledge graph. The learning path moves from Cypher fundamentals into Neo4j graph ETL, then into a LangGraph-powered Corrective RAG workflow that retrieves structured graph evidence.

The core progression in this repo is:

- model a medical domain as a typed knowledge graph
- write Cypher queries for node, relationship, and multi-hop traversal patterns
- load curated drug-interaction data into Neo4j with constraints, indexes, `UNWIND`, and `MERGE`
- use LLM-based entity extraction to bridge unstructured clinical text and graph structure
- build an Agentic GraphRAG pipeline with routing, retrieval, grading, rewriting, and generation
- compare Graph RAG against Vector RAG for relational medical questions

Across this repo, the central engineering idea is:

- **Graphs make relationships explicit**
- **Cypher makes multi-hop retrieval controllable**
- **Agentic CRAG makes retrieval quality part of the workflow**

This README is written as a learning showcase based on:

- `notebooks/`
- `utils/`
- `scripts/`
- `config/`
- `data/raw/drug_interactions.json`
- `docs/`

## Important Note

This week is not a generic RAG chatbot. It is a **knowledge-graph retrieval lab**:

- the knowledge source is structured as Neo4j nodes and relationships
- retrieval uses Cypher graph traversal instead of vector similarity over text chunks
- LangGraph is used to make the CRAG workflow explicit
- current validation is notebook/script-based because this checkout does not include a project-owned automated `tests/` directory

That makes Week 11 valuable because it shows not only **what GraphRAG is**, but also **when graph retrieval is a better fit than vector retrieval**.

## What Was Built

This project builds a drug-interaction knowledge graph and an agentic GraphRAG pipeline:

```text
Raw Drug Interaction Data
  -> schema design
     -> Drug
     -> Condition
     -> SideEffect
     -> DrugClass
  -> Neo4j constraints and indexes
  -> batch ingestion with UNWIND + MERGE
  -> relationship creation
     -> INTERACTS_WITH
     -> TREATS
     -> CAUSES_SIDE_EFFECT
     -> CONTRAINDICATED_FOR
     -> BELONGS_TO_CLASS
  -> queryable medical knowledge graph
```

Agentic GraphRAG flow:

```text
User Question
  -> Router
     -> chitchat
     -> general_medical
     -> drug_interaction
  -> Entity Resolution
  -> Graph Retriever
     -> single-hop Cypher queries
     -> multi-hop Cypher queries
     -> drug-interaction queries
  -> Relevance Grader
     -> relevant: generate answer
     -> not relevant: rewrite query and retry
  -> Answer Generator
     -> graph-grounded response
     -> medical safety reminder
```

Core implementation pieces:

- Cypher fundamentals notebook in `notebooks/00_cypher_fundamentals.ipynb`
- graph schema and ETL notebook in `notebooks/01_knowledge_graphs_and_etl.ipynb`
- LangGraph CRAG notebook in `notebooks/02_agentic_graph_rag.ipynb`
- Neo4j driver wrapper in `utils/neo4j_client.py`
- LLM provider abstraction in `utils/llm_services.py`
- prompt templates in `utils/prompts.py`
- configuration loader in `utils/config.py`
- graph initialization script in `scripts/init_graph.py`
- graph seeding script in `scripts/seed_graph.py`
- curated drug-interaction dataset in `data/raw/drug_interactions.json`

## What I Learned

### 1. Knowledge graphs make relationships first-class

The project shows that drug-interaction questions are often relational:

- which drugs interact
- what severity the interaction has
- what mechanism causes the issue
- what side effects drugs share
- which drug classes connect multiple medications
- which conditions create contraindications

Main takeaway: graph structure is valuable when the relationships are as important as the entities.

### 2. Cypher is a pattern language for graph retrieval

The Cypher notebook breaks down:

- node patterns
- relationship directions
- `MATCH` vs `OPTIONAL MATCH`
- filtering with `WHERE`
- aggregation
- `WITH` query stages
- variable-length paths
- `CREATE`, `MERGE`, `SET`, `REMOVE`, and `DELETE`
- `UNWIND`
- `UNION`
- list comprehensions
- diamond and triangle graph patterns

Main takeaway: Cypher is not just SQL with arrows. It is a retrieval language built around patterns and paths.

### 3. Direction matters in graph modeling

The schema encodes semantics through relationship direction:

- `(Drug)-[:TREATS]->(Condition)`
- `(Drug)-[:CAUSES_SIDE_EFFECT]->(SideEffect)`
- `(Drug)-[:CONTRAINDICATED_FOR]->(Condition)`
- `(Drug)-[:BELONGS_TO_CLASS]->(DrugClass)`
- `(Drug)-[:INTERACTS_WITH]->(Drug)`

Main takeaway: graph direction is part of the meaning. Query direction and relationship direction must be designed intentionally.

### 4. Constraints and indexes make graph ingestion safer

The scripts create uniqueness constraints and name indexes for the main labels:

- `Drug`
- `Condition`
- `SideEffect`
- `DrugClass`

Main takeaway: graph ingestion should be repeatable. Constraints and `MERGE` protect the graph from duplicate nodes during reruns.

### 5. `UNWIND` plus `MERGE` is the core batch-ingestion pattern

The seeding script writes nodes and relationships in batches by passing rows into Cypher.

Main takeaway: production-style graph ETL should be idempotent and batch-oriented, not a loop of one-off string-built queries.

### 6. LLM extraction bridges unstructured text and graph structure

Notebook 01 uses structured LLM extraction to identify:

- drugs
- conditions
- side effects
- drug classes
- interactions
- evidence quotes
- severity and mechanism details

Main takeaway: LLMs can help transform messy text into graph-ready entities and relationships, but the output still needs schema constraints and validation.

### 7. GraphRAG is strongest for relational questions

Notebook 02 compares Graph RAG and Vector RAG:

- Vector RAG is strong for broad semantic similarity
- Graph RAG is strong for precise relationship traversal
- multi-hop questions are natural in graph retrieval
- typed relationships make evidence easier to explain

Main takeaway: Graph RAG is not a replacement for Vector RAG. It solves a different retrieval problem.

### 8. CRAG turns retrieval quality into a workflow decision

The LangGraph agent grades retrieved graph context and rewrites the query when the context is weak.

Main takeaway: Agentic RAG should not blindly generate from weak context. Grading and query rewriting make retrieval failure visible and recoverable.

## Current Repository Assets

The checked-in repo currently includes:

- `3` notebooks in `notebooks/`
- `4` utility modules in `utils/`
- `2` operational scripts in `scripts/`
- `2` config files in `config/`
- `1` Cypher practice document in `docs/`
- `1` curated drug-interaction JSON dataset in `data/raw/`

The dataset currently contains:

- `80` drugs
- `244` drug-drug interactions
- `19` clinical text passages
- `23` drug classes
- `259` unique condition terms across treatments and contraindications
- `135` unique side-effect terms

The graph schema uses:

- node labels: `Drug`, `Condition`, `SideEffect`, `DrugClass`
- relationship types: `INTERACTS_WITH`, `TREATS`, `CAUSES_SIDE_EFFECT`, `CONTRAINDICATED_FOR`, `BELONGS_TO_CLASS`

## Detailed Notebook Learnings

### `notebooks/00_cypher_fundamentals.ipynb`

Main topics:

- connecting to Neo4j
- node pattern notation
- relationship direction notation
- typed and untyped relationships
- `MATCH` and `OPTIONAL MATCH`
- filtering with `WHERE`
- projection, aliasing, ordering, paging
- aggregations
- `WITH` query chaining
- variable-length paths
- `CREATE`, `MERGE`, and mutation clauses
- `UNWIND`
- `UNION`
- list comprehensions
- diamond and triangle patterns

Main implementation takeaway:

- graph retrieval becomes much clearer once node and relationship patterns are understood as the basic alphabet of Cypher.

### `notebooks/01_knowledge_graphs_and_etl.ipynb`

Main topics:

- connecting to Neo4j Aura
- designing the drug-interaction graph schema
- creating constraints and indexes
- querying sample graph data with Cypher
- loading the full curated dataset
- using `UNWIND` and `MERGE` for batch ingestion
- extracting graph entities from clinical text with an LLM
- validating extracted entities and relationships with structured schemas

Main implementation takeaway:

- knowledge-graph ETL needs both data modeling and ingestion discipline; the graph is only useful if nodes, edges, and properties stay consistent.

### `notebooks/02_agentic_graph_rag.ipynb`

Main topics:

- defining graph-agent state
- prompt and schema setup
- entity resolution
- graph retrieval through Cypher
- single-hop and multi-hop retrieval
- CRAG node definitions
- LangGraph conditional edges
- query rewriting loop
- full agent testing
- Graph RAG vs Vector RAG comparison

Main implementation takeaway:

- GraphRAG becomes agentic when retrieval is graded, rewritten, and retried instead of treated as a one-shot lookup.

## Source Code Learnings

### 1. `utils/neo4j_client.py`

What it implements:

- Neo4j driver wrapper
- context-manager interface
- connectivity verification
- parameterized read and write queries
- batch writes through `$batch`
- node and relationship count helpers
- schema introspection for labels and relationship types

Important behavior:

- query values are passed as parameters instead of interpolated into Cypher strings
- `batch_write()` supports the `UNWIND $batch AS row` ingestion pattern
- schema introspection powers status checks and notebook feedback

### 2. `scripts/init_graph.py`

What it implements:

- Neo4j schema initialization
- uniqueness constraints for graph labels
- name indexes for faster lookups
- optional graph cleanup through `--clean`
- final graph state reporting

Important behavior:

- schema setup is safe to rerun because constraints and indexes use `IF NOT EXISTS`
- the clean path uses `DETACH DELETE`, so it intentionally removes nodes and relationships before rebuilding

### 3. `scripts/seed_graph.py`

What it implements:

- JSON dataset loading
- Pydantic validation for drug and interaction records
- graph schema setup before ingestion
- batched node creation
- relationship creation for treatments, side effects, contraindications, classes, and interactions
- final graph count validation

Important behavior:

- `MERGE` keeps seeding idempotent
- interaction relationships store severity, mechanism, effect, recommendation, and source metadata
- dataset summary counts are printed before graph writes

### 4. `utils/config.py`

What it implements:

- config loading from `config/params.yaml` and `config/models.yaml`
- `.env` secret loading
- provider and model tier resolution
- OpenRouter and direct-provider API key lookup
- Neo4j environment configuration
- project path resolution
- runtime validation and non-secret config dumping

Important behavior:

- secrets stay outside YAML config
- model and provider changes remain declarative
- required Neo4j and LLM credentials are validated before runtime workflows

### 5. `utils/llm_services.py`

What it implements:

- two-model LLM factory
- general LLM for routing, grading, generation, and lightweight tasks
- strong LLM for entity extraction and entity resolution
- OpenAI-compatible provider construction for OpenRouter, OpenAI, and Groq
- embedding factory

Important behavior:

- the project separates fast/cost-effective tasks from high-accuracy extraction tasks
- provider differences are hidden behind a single factory interface

### 6. `utils/prompts.py`

What it implements:

- entity extraction prompts
- entity resolution prompt
- router prompt
- relevance grader prompt
- query rewriter prompt
- answer generator prompt
- general medical prompt
- chitchat response

Important behavior:

- prompts are centralized instead of being scattered across notebook cells
- each CRAG stage has a narrow prompt responsibility
- generator instructions require graph-grounded answers and medical safety reminders

## Config and Data Learnings

### `config/params.yaml`

This file controls runtime behavior for:

- provider and model tier
- LLM temperature, token limit, and streaming
- embedding tier and batch settings
- Neo4j environment variable names
- extraction chunking settings
- graph retrieval settings
- CRAG retry count
- data paths and logging

Key values currently set:

- provider default: `openai`
- model tier: `general`
- LLM temperature: `0.0`
- max tokens: `2000`
- embedding tier: `small`
- extraction model tier: `strong`
- extraction chunk size / overlap: `1000 / 150`
- retrieval max hops: `2`
- retrieval top-k: `5`
- fuzzy match threshold: `0.8`
- agent max retries: `2`

### `config/models.yaml`

This file defines chat and embedding model mappings for:

- `openrouter`
- `openai`
- `anthropic`
- `google`
- `groq`
- `deepseek`

Engineering value:

- the same notebooks can run against different providers
- general, strong, and reasoning model tiers stay explicit
- embedding dimensions are documented alongside model choices

### `data/raw/drug_interactions.json`

This file is the curated domain dataset for the week.

It contains:

- drug records with aliases, classes, descriptions, treatments, side effects, and contraindications
- interaction records with severity, mechanism, effect, and recommendation
- clinical text passages used for extraction exercises

Design value:

- structured data supports deterministic graph seeding
- text passages support LLM extraction practice
- the same domain can demonstrate schema design, Cypher traversal, and agentic retrieval

## Tests and Validation

### Existing validation coverage

This checkout does **not** include a project-owned automated `tests/` directory or pytest configuration.

Validation currently happens through:

- `scripts/init_graph.py`, which verifies Neo4j connectivity, creates constraints/indexes, and reports graph counts
- `scripts/seed_graph.py`, which validates dataset records with Pydantic and reports loaded graph counts
- `make status`, which checks Neo4j connectivity and prints node/relationship counts
- notebook execution, especially the "Test the Agent" section in `notebooks/02_agentic_graph_rag.ipynb`

### Test execution result

No automated test suite was run because no project-owned tests are present in the Week 11 folder.

### Recommended test expansion

The most useful next tests would be:

- dataset schema tests for `drug_interactions.json`
- config helper tests for provider and path resolution
- Neo4j client tests using a fake driver
- seed-script tests that validate generated Cypher parameters without touching Neo4j
- prompt-output parser tests for router, grader, and rewriter behavior
- entity-resolution tests for exact, alias, and fuzzy matches
- graph-retriever tests for single-hop and multi-hop query construction
- LangGraph CRAG tests with fake LLMs and fake retrieval outputs

## Learning Outcomes

By completing this project, the main learning outcomes are:

- understanding when a knowledge graph is a better retrieval structure than text chunks
- designing graph schemas with meaningful node labels and relationship types
- writing Cypher for both simple lookup and multi-hop traversal
- using constraints, indexes, `UNWIND`, and `MERGE` for repeatable graph ETL
- using LLMs for structured entity and relationship extraction
- building an agentic GraphRAG workflow with LangGraph
- grading retrieved context before generation
- rewriting weak queries to improve graph retrieval
- comparing Graph RAG and Vector RAG tradeoffs clearly
- identifying where automated tests should be added around graph and agent boundaries

## Practical Engineering Lessons From This Repo

- design the graph schema before writing retrieval logic
- use relationship direction as part of the domain model
- keep Cypher values parameterized
- make graph seeding idempotent with `MERGE`
- batch graph writes with `UNWIND`
- use stronger models for extraction and cheaper models for routine agent nodes
- centralize prompts so agent stages can be changed without notebook sprawl
- treat retrieval grading as a first-class step in RAG
- test graph-agent systems with fakes before depending on live Neo4j and live LLM calls

## Tradeoffs Highlighted by This Repo

### GraphRAG tradeoffs

- strong for structured relationship and multi-hop questions
- requires schema design and graph ingestion work before retrieval is useful

### Vector RAG tradeoffs

- strong for broad semantic similarity
- weak for precise relationship traversal unless relationships are explicitly present in retrieved chunks

### Cypher tradeoffs

- precise and explainable retrieval
- requires understanding directions, labels, properties, and path patterns

### LLM extraction tradeoffs

- helps convert unstructured text into graph-ready records
- requires validation because extraction can miss, normalize, or over-infer entities

### CRAG tradeoffs

- grading and rewriting improve answer grounding
- retry loops add latency and more moving parts

### Testing tradeoffs

- live graph and live LLM tests are expensive and brittle
- fake-driver and fake-LLM tests can cover most routing, parsing, and graph-query logic quickly

## Skills and Technical Patterns

This repo covers:

- Neo4j Aura setup
- Cypher node and relationship patterns
- relationship direction modeling
- `MATCH`, `OPTIONAL MATCH`, `WHERE`, `WITH`, and `RETURN`
- variable-length graph traversal
- `CREATE` vs `MERGE`
- `UNWIND` batch ingestion
- uniqueness constraints and indexes
- graph schema design
- Pydantic data validation
- LLM-powered entity extraction
- entity resolution
- LangGraph agent state
- CRAG routing, grading, rewriting, and generation
- single-hop and multi-hop graph retrieval
- Graph RAG vs Vector RAG comparison
- prompt centralization
- provider/model abstraction
- validation planning for graph-agent systems

## Notebook Order

Recommended practical order:

1. `notebooks/01_knowledge_graphs_and_etl.ipynb`
2. `notebooks/00_cypher_fundamentals.ipynb`
3. `notebooks/02_agentic_graph_rag.ipynb`

Note: the Cypher notebook is numbered `00`, but it expects a populated graph. Running Notebook 01 first creates the graph used for hands-on Cypher practice.

## Project Structure

```text
Week 11/
|-- config/
|   |-- models.yaml
|   `-- params.yaml
|-- data/
|   `-- raw/
|       `-- drug_interactions.json
|-- docs/
|   `-- Cypher_Practice_Quiz.docx
|-- notebooks/
|   |-- 00_cypher_fundamentals.ipynb
|   |-- 01_knowledge_graphs_and_etl.ipynb
|   `-- 02_agentic_graph_rag.ipynb
|-- scripts/
|   |-- init_graph.py
|   `-- seed_graph.py
|-- utils/
|   |-- __init__.py
|   |-- config.py
|   |-- llm_services.py
|   |-- neo4j_client.py
|   `-- prompts.py
|-- .env.example
|-- .gitignore
|-- Makefile
|-- pyproject.toml
|-- README.md
|-- READMEOriginal.md
`-- requirements.txt
```

## Final Takeaways

Week 11 moved from vector-first retrieval into **relationship-first retrieval**.

The biggest learning is that GraphRAG is valuable when the answer depends on explicit structure:

- which entities are connected
- what relationship type connects them
- how far apart they are
- what properties describe the edge
- whether multiple paths support the answer

The agentic layer then adds retrieval discipline:

- route the question
- resolve entities
- retrieve graph context
- grade relevance
- rewrite when needed
- generate only from grounded evidence

This week made the jump from "I can retrieve similar text" to "I can retrieve and reason over explicit relationships."

## Credits

This project was completed as part of the AI Engineer Essentials course by Zuu Crew, guided by tutor-led materials and exercises.
