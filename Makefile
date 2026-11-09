.PHONY: build install test clean plasmoid run-plasmoid

build:
	go build -o kef .

install:
	go install .

plasmoid:
	$(MAKE) -C plasmoid install

run-plasmoid:
	$(MAKE) -C plasmoid run

test:
	go test ./...

clean:
	rm -f kef
