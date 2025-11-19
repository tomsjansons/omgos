#!/bin/bash

self=$0
op=$1

echo "op: '$op'"
case $op in 
	"build")
		clang main.c -o ./out/main
		;;
	"run")
		"$self" build
		./out/main
		;;
	*)
	echo "unknown '$op'"
	;;
esac
