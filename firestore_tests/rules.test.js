// firestore.rules için izin ve red testleri. Yalnızca bilgisayardaki emülatörde
// çalışır; gerçek Firebase projesine bağlanmaz.
//   cd firestore_tests && npm install && npm test
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-campusflow',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const email = 'ayse@example.org';

// Doğrulanmış "ayse" kullanıcısı olarak bağlanan veritabanı.
const as = (uid, token = { email, email_verified: true }) =>
  env.authenticatedContext(uid, token).firestore();

const profile = (changes = {}) => ({
  displayName: 'Ayşe Yılmaz',
  email,
  university: 'Kütahya Dumlupınar Üniversitesi',
  department: 'Bilgisayar Mühendisliği',
  year: 3,
  interests: ['Müzik'],
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...changes,
});

const createOwn = () => setDoc(doc(as('ayse'), 'users/ayse'), profile());

const createdAt = async () =>
  (await getDoc(doc(as('ayse'), 'users/ayse'))).data().createdAt;

test('verified user creates, reads and updates own profile', async () => {
  await assertSucceeds(createOwn());
  await assertSucceeds(getDoc(doc(as('ayse'), 'users/ayse')));
  await assertSucceeds(
    setDoc(
      doc(as('ayse'), 'users/ayse'),
      profile({ department: 'Elektrik', createdAt: await createdAt() }),
    ),
  );
});

test('signed out and unverified users have no access', async () => {
  await createOwn();
  const signedOut = env.unauthenticatedContext().firestore();
  const unverified = as('ayse', { email, email_verified: false });
  for (const db of [signedOut, unverified]) {
    await assertFails(getDoc(doc(db, 'users/ayse')));
    await assertFails(setDoc(doc(db, 'users/ayse'), profile()));
  }
});

test('nobody can touch another profile or list users', async () => {
  await createOwn();
  const other = as('mehmet', { email, email_verified: true });
  await assertFails(getDoc(doc(other, 'users/ayse')));
  await assertFails(setDoc(doc(other, 'users/ayse'), profile()));
  await assertFails(updateDoc(doc(other, 'users/ayse'), { year: 1 }));
  await assertFails(setDoc(doc(other, 'users/yeni'), profile()));
  await assertFails(getDocs(collection(as('ayse'), 'users')));
});

test('unexpected fields and wrong values are rejected', async () => {
  const wrong = [
    { isAdmin: true },
    { adminUids: ['ayse'] },
    { password: 'gizli' },
    { email: 'baskasi@example.org' },
    { university: 'Başka Üniversite' },
    { displayName: ' ' },
    { department: 'x'.repeat(101) },
    { year: '3' },
    { year: 7 },
    { interests: 'Müzik' },
    { interests: [1] },
    { interests: Array(11).fill('a') },
    { interests: ['x'.repeat(41)] },
    { createdAt: Timestamp.fromMillis(0) },
    { updatedAt: Timestamp.fromMillis(0) },
  ];
  for (const change of wrong) {
    await assertFails(
      setDoc(doc(as('ayse'), 'users/ayse'), profile(change)),
    );
  }
  const missing = profile();
  delete missing.department;
  await assertFails(setDoc(doc(as('ayse'), 'users/ayse'), missing));
});

test('creation time and email cannot change; profile cannot be deleted', async () => {
  await createOwn();
  const own = doc(as('ayse'), 'users/ayse');
  await assertFails(setDoc(own, profile()));
  await assertFails(
    updateDoc(own, { email: 'x@example.org', updatedAt: serverTimestamp() }),
  );
  await assertFails(
    updateDoc(own, { isAdmin: true, updatedAt: serverTimestamp() }),
  );
  await assertFails(deleteDoc(own));
});

test('a hand made document without createdAt can be completed once', async () => {
  await env.withSecurityRulesDisabled((context) =>
    setDoc(doc(context.firestore(), 'users/ayse'), { displayName: 'Ayşe' }),
  );
  await assertSucceeds(createOwn());
});

test('other collections stay closed, even for verified users', async () => {
  for (const path of [
    'clubs/yazilim',
    'memberships/yazilim_ayse',
    'events/e1',
    'registrations/e1_ayse',
    'users/ayse/favorites/e1',
    'tasks/t1',
    'reports/e1',
  ]) {
    await assertFails(getDoc(doc(as('ayse'), path)));
    await assertFails(setDoc(doc(as('ayse'), path), { a: 1 }));
  }
});
