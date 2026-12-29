// Security tests: run the real rules files on the Firebase emulators.
//   cd test/security && npm ci && npm test      (needs Node 20+ and Java 21+)
import { after, before, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, setDoc,
} from 'firebase/firestore';
import { deleteObject, getBytes, ref, uploadBytes } from 'firebase/storage';

let env;
const read = (name) => readFileSync(new URL(`../../${name}`, import.meta.url), 'utf8');

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-rabta',
    firestore: { rules: read('firestore.rules') },
    storage: { rules: read('storage.rules') },
  });
});
after(() => env.cleanup());

const partner = 'users/alice/partners/p1';

describe('Firestore', () => {
  const db = (uid) =>
    (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).firestore();

  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), partner), { name: 'x' }));
  });

  test('owner can read, write, list and delete', async () => {
    await assertSucceeds(getDoc(doc(db('alice'), partner)));
    await assertSucceeds(getDocs(collection(db('alice'), 'users/alice/partners')));
    await assertSucceeds(setDoc(doc(db('alice'), 'users/alice'), { plan: 'free' }));
    await assertSucceeds(deleteDoc(doc(db('alice'), partner)));
  });

  test('user B cannot read, list, write or delete data of user A', async () => {
    await assertFails(getDoc(doc(db('bob'), partner)));
    await assertFails(getDoc(doc(db('bob'), 'users/alice')));
    await assertFails(getDocs(collection(db('bob'), 'users/alice/partners')));
    await assertFails(setDoc(doc(db('bob'), partner), { name: 'hacked' }));
    await assertFails(deleteDoc(doc(db('bob'), partner)));
  });

  test('signed-out visitors have no access', async () => {
    await assertFails(getDoc(doc(db(null), partner)));
    await assertFails(setDoc(doc(db(null), partner), { name: 'x' }));
  });

  test('collection group queries and other paths are denied', async () => {
    await assertFails(getDocs(collectionGroup(db('alice'), 'partners')));
    await assertFails(setDoc(doc(db('alice'), 'public/x'), { a: 1 }));
    await assertFails(getDocs(collection(db('alice'), 'users')));
  });
});

describe('Storage', () => {
  const pdf = { contentType: 'application/pdf' };
  const file = (uid, path = 'users/alice/documents/a.pdf') =>
    ref((uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).storage(), path);
  const bytes = (n) => new Uint8Array(n);

  beforeEach(() => env.clearStorage());

  test('owner can upload, read and delete allowed files', async () => {
    await assertSucceeds(uploadBytes(file('alice'), bytes(10), pdf));
    await assertSucceeds(getBytes(file('alice')));
    await assertSucceeds(deleteObject(file('alice')));
  });

  test('user B and visitors cannot touch files of user A', async () => {
    await assertSucceeds(uploadBytes(file('alice'), bytes(10), pdf));
    for (const uid of ['bob', null]) {
      await assertFails(getBytes(file(uid)));
      await assertFails(uploadBytes(file(uid), bytes(10), pdf));
      await assertFails(deleteObject(file(uid)));
    }
  });

  test('wrong types, large files and other paths are denied', async () => {
    await assertFails(uploadBytes(file('alice'), bytes(10), { contentType: 'text/html' }));
    await assertFails(uploadBytes(file('alice'), bytes(10 * 1024 * 1024 + 1), pdf));
    await assertFails(uploadBytes(file('alice', 'shared/a.pdf'), bytes(10), pdf));
  });
});
