.PHONY: lint test coverage

lint:
	@! grep -REn --include='*.dart' 'class[[:space:]]+_[[:alnum:]]' lib test
	flutter analyze

test:
	flutter test

coverage:
	flutter test --coverage
