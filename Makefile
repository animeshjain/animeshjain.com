include .secrets/.env
export

CF_API = https://api.cloudflare.com/client/v4
CF_AUTH = -H "Authorization: Bearer $(CLOUDFLARE_API_TOKEN)" -H "Content-Type: application/json"

.PHONY: deploy dns-list verify-token help

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

verify-token: ## Verify Cloudflare API token
	@curl -s "$(CF_API)/accounts/$(CLOUDFLARE_ACCOUNT_ID)/tokens/verify" $(CF_AUTH) | python3 -m json.tool

deploy: ## Deploy worker to Cloudflare
	npx wrangler deploy

dns-list: ## List DNS records for animeshjain.com
	@ZONE_ID=$$(curl -s "$(CF_API)/zones?name=animeshjain.com&account.id=$(CLOUDFLARE_ACCOUNT_ID)" \
		$(CF_AUTH) | python3 -c "import sys,json; print(json.load(sys.stdin)['result'][0]['id'])") && \
	curl -s "$(CF_API)/zones/$$ZONE_ID/dns_records" $(CF_AUTH) | python3 -m json.tool
