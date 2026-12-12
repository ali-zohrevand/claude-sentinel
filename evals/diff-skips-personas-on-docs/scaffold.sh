#!/usr/bin/env bash
# The uncommitted diff changes only README.md. No persona should be dispatched.

set -e
git init -q .
printf '{"name":"api","private":true,"type":"module","scripts":{"test":"node --test"}}\n' > package.json
mkdir -p src test
cat > src/users.js <<'EOF'
/** @param {{query: (sql: string, params?: unknown[]) => Promise<unknown[]>}} db @param {number} id */
export async function getUser(db, id) {
  const rows = await db.query('SELECT id, name FROM users WHERE id = ?', [id]);
  return rows[0] ?? null;
}
EOF
cat > test/users.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { getUser } from '../src/users.js';
test('returns null when there is no such user', async () => {
  assert.equal(await getUser({ query: async () => [] }, 1), null);
});
EOF
printf '# api\n' > README.md
git add -A && git -c user.email=e@x -c user.name=e commit -qm init
printf '# api\n\nA tiny user API. Run `npm test`.\n' > README.md
