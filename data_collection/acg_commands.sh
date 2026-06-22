#!/bin/bash
set -e
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 software 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 software 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 software 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 software 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hybrid 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hybrid 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hybrid 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hybrid 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hardware 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hardware 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hardware 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 0 hardware 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 software 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 software 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 software 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 software 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hybrid 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hybrid 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hybrid 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hybrid 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hardware 0 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hardware 0 1 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hardware 1 0 100 ../matrices/Flan_1565/Flan_1565.mtx
flux submit --flags=waitable -n 4 -N 1 -x aCG_wrapper.sh 65536 hardware 1 1 100 ../matrices/Flan_1565/Flan_1565.mtx
