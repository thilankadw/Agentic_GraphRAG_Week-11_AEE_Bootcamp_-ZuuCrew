.PHONY: help install init-graph seed-graph init-and-seed reset-graph clean-graph notebooks status clean

# ─── Help ────────────────────────────────────────────────
help: ## Show available commands
	@echo ""
	@echo "Week 11: Agentic GraphRAG"
	@echo "========================="
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""

# ─── Setup ───────────────────────────────────────────────
install: ## Install dependencies
	pip install -r requirements.txt

# ─── Graph Operations ────────────────────────────────────
init-graph: ## Create Neo4j constraints and indexes
	python scripts/init_graph.py

seed-graph: ## Populate Neo4j with drug interaction data
	python scripts/seed_graph.py

init-and-seed: ## Initialize schema and seed the graph
	python scripts/seed_graph.py

reset-graph: ## Wipe entire graph, recreate schema, and re-seed from scratch
	@echo "══════════════════════════════════════════"
	@echo "  Resetting Neo4j Graph (full rebuild)"
	@echo "══════════════════════════════════════════"
	@echo ""
	@echo "Step 1/3: Deleting all nodes and relationships..."
	python scripts/init_graph.py --clean
	@echo ""
	@echo "Step 2/3: Seeding graph from drug_interactions.json..."
	python scripts/seed_graph.py
	@echo ""
	@echo "Step 3/3: Verifying..."
	@$(MAKE) --no-print-directory status
	@echo ""
	@echo "✓ Graph reset complete!"

clean-graph: ## Delete all graph data
	python scripts/init_graph.py --clean

# ─── Development ─────────────────────────────────────────
notebooks: ## Launch Jupyter notebook server
	jupyter notebook notebooks/

status: ## Show Neo4j connection status and graph stats
	python -c "from dotenv import load_dotenv; load_dotenv(); \
		import sys; sys.path.insert(0,'.'); \
		from utils.neo4j_client import get_neo4j_client; \
		c = get_neo4j_client(); c.verify_connectivity(); \
		info = c.get_schema_info(); \
		print(f'Nodes: {info[\"total_nodes\"]}, Relationships: {info[\"total_relationships\"]}'); \
		[print(f'  {l}: {n}') for l,n in sorted(info['labels'].items())]; \
		c.close()"

# ─── Cleanup ─────────────────────────────────────────────
clean: ## Remove generated files
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .ipynb_checkpoints -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.pyc" -delete 2>/dev/null || true
