.PHONY: build install test clean

build:
	go build -o kef .

install:
	go install .

test:
	go test ./...

clean:
	rm -f kef
