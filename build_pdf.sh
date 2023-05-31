#!/bin/sh

pandoc -t pdf --toc --css=./styles.css -F mermaid-filter -o output.pdf Home.md Clean\ Architecture.md Software\ Design\ Pattern.md Tests.md Programming\ Principles.md  Refactoring.md
