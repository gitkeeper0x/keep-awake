.PHONY: test spec docs

test:
	swift test

spec:
	@sed -n '1,80p' SPEC.md

docs:
	@ls -1 docs
