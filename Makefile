.PHONY: install check
install: ## install skill into a project: make install DIR=/path/to/app
	bash scripts/install.sh $(DIR)
check: ## run static scanners against a repo: make check DIR=/path/to/app
	bash scripts/run_static_checks.sh $(DIR)
