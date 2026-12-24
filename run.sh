# recharts: --node 24 --shards 5; 0 = types, lint; 1-3 = library tests; 4 = new tests on the previous commit
npm ci > /tmp/i.log 2>&1 || { tail -20 /tmp/i.log; exit 1; }
U=test/chart/BarChart.spec.tsx; F="src/state/selectors/combiners/combineAllBarPositions.ts src/state/selectors/combiners/combineBarSizeList.ts"; T=test/state/selectors/combiners/combineAllBarPositions.spec.ts
case $SHARD in
0) npm run check-types-lib 2>&1 | tail -15; npm run check-types-test 2>&1 | tail -15; npx eslint $F $T $U; npx prettier --check $F $T $U;;
4) git fetch -q --depth 2 origin "$(git rev-parse HEAD)"; git checkout -q HEAD~1 -- $F; npx vitest run --config vitest.config.mts --project unit:lib $T $U 2>&1 | tail -60 || true;;
*) npx vitest run --config vitest.config.mts --project unit:lib --shard $SHARD/3 > /tmp/t.log 2>&1 || r=1; grep -E "FAIL|Tests|Test Files" /tmp/t.log | tail -30; exit ${r:-0};;
esac
