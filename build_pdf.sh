#!/bin/sh

pandoc -t pdf --toc --css=style.css -F mermaid-filter -V colorlinks=true -V linkcolor=blue -V urlcolor=blue -V toccolor=gray -o output.pdf Home.md Clean\ Architecture.md Software\ Design\ Pattern.md Tests.md Programming\ Principles.md  Refactoring.md