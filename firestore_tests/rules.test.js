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
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
} from 'firebase/firestore';
import assert from 'node:assert/strict';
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

async function seedClubs() {
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await Promise.all([
      setDoc(doc(db, 'clubs/yazilim'), {
        name: 'Yazılım Topluluğu', category: 'technology',
        description: 'Atölyeler', contact: 'yazilim@example.org',
        adminUids: ['yoneticiA'], logoUrl: null,
      }),
      setDoc(doc(db, 'clubs/fotograf'), {
        name: 'Fotoğraf Topluluğu', category: 'arts',
        description: 'Fotoğraf yürüyüşleri', contact: 'fotograf@example.org',
        adminUids: ['yoneticiB'], logoUrl: null,
      }),
    ]);
  });
}

const membership = (changes = {}) => ({
  clubId: 'yazilim', userId: 'ayse', displayName: 'Ayşe Yılmaz',
  status: 'pending', createdAt: serverTimestamp(), ...changes,
});
const application = (uid, id = 'yazilim_ayse') => doc(as(uid), 'memberships', id);
const memberQuery = (uid, field, value) =>
  query(collection(as(uid), 'memberships'), where(field, '==', value));

test('verified users browse clubs, while only the assigned manager edits profile fields', async () => {
  await seedClubs();
  const own = doc(as('yoneticiA'), 'clubs/yazilim');
  await assertSucceeds(getDocs(collection(as('ayse'), 'clubs')));
  await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'clubs')));
  await assertFails(getDoc(doc(as('ayse', { email_verified: false }), 'clubs/yazilim')));
  await assertSucceeds(updateDoc(own, {
    description: 'Yeni açıklama', contact: 'yeni@example.org',
  }));
  await assertFails(updateDoc(own, { adminUids: ['ayse'] }));
  await assertFails(updateDoc(own, { name: 'Başka ad' }));
  await assertFails(updateDoc(own, { contact: '  ' }));
  await assertFails(updateDoc(own, { description: 'a'.repeat(1001) }));
  await assertFails(updateDoc(doc(as('yoneticiB'), 'clubs/yazilim'), { contact: 'b' }));
  await assertFails(updateDoc(doc(as('ayse'), 'clubs/yazilim'), { contact: 'a' }));
  await assertFails(setDoc(doc(as('yoneticiA'), 'clubs/yeni'), { adminUids: ['yoneticiA'] }));
  await assertFails(deleteDoc(own));
});

test('applications require verified ownership, a real club, fixed ID and profile name', async () => {
  await seedClubs();
  await createOwn();
  const own = application('ayse');
  await assertFails(setDoc(own, membership({ userId: 'mehmet' })));
  await assertFails(setDoc(own, membership({ displayName: 'Başkasının adı' })));
  await assertFails(setDoc(own, membership({ email })));
  await assertFails(setDoc(own, membership({ status: 'approved' })));
  await assertFails(setDoc(own, membership({ createdAt: Timestamp.fromMillis(0) })));
  await assertFails(setDoc(application('ayse', 'yanlis'), membership()));
  await assertFails(setDoc(application('ayse', 'bilinmeyen_ayse'), membership({ clubId: 'bilinmeyen' })));
  await assertFails(setDoc(application('mehmet', 'yazilim_mehmet'), membership({ userId: 'mehmet' })));
  await assertFails(setDoc(doc(as('ayse', { email_verified: false }), 'memberships/yazilim_ayse'), membership()));
  await assertSucceeds(setDoc(own, membership()));
  await assertFails(setDoc(own, membership()));
  await assertFails(deleteDoc(own));
});

test('only one of two simultaneous applications can create the same membership', async () => {
  await seedClubs();
  await createOwn();
  const results = await Promise.allSettled([
    setDoc(application('ayse'), membership()),
    setDoc(application('ayse'), membership()),
  ]);
  assert.equal(results.filter((result) => result.status === 'fulfilled').length, 1);
  const failure = results.find((result) => result.status === 'rejected');
  assert.equal(failure.reason.code, 'permission-denied');
  const snapshot = await assertSucceeds(getDocs(memberQuery('ayse', 'userId', 'ayse')));
  assert.equal(snapshot.size, 1);
});

test('student and manager queries are limited to own memberships and assigned club', async () => {
  await seedClubs();
  await createOwn();
  await assertSucceeds(setDoc(application('ayse'), membership()));
  await assertSucceeds(setDoc(application('ayse', 'fotograf_ayse'), membership({ clubId: 'fotograf' })));
  assert.equal((await assertSucceeds(getDocs(memberQuery('ayse', 'userId', 'ayse')))).size, 2);
  assert.equal((await assertSucceeds(getDocs(memberQuery('yoneticiA', 'clubId', 'yazilim')))).size, 1);
  assert.equal((await assertSucceeds(getDocs(memberQuery('yoneticiB', 'clubId', 'fotograf')))).size, 1);
  await assertFails(getDocs(memberQuery('yoneticiA', 'clubId', 'fotograf')));
  await assertFails(getDocs(memberQuery('yoneticiB', 'clubId', 'yazilim')));
  await assertFails(getDocs(memberQuery('mehmet', 'userId', 'ayse')));
  await assertFails(getDocs(collection(as('yoneticiA'), 'memberships')));
  await assertFails(getDoc(application('mehmet')));
  await assertFails(getDoc(application('yoneticiB')));
  await assertFails(getDoc(doc(as('ayse', { email_verified: false }), 'memberships/yazilim_ayse')));
});

test('the assigned manager can reject, approve and remove; the owner can reapply', async () => {
  await seedClubs();
  await createOwn();
  const own = application('ayse');
  const admin = application('yoneticiA');
  await assertSucceeds(setDoc(own, membership()));
  const original = (await getDoc(own)).data();
  await assertFails(updateDoc(own, { status: 'approved' }));
  await assertFails(updateDoc(own, { status: 'pending' }));
  await assertFails(updateDoc(application('yoneticiB'), { status: 'approved' }));
  await assertFails(updateDoc(admin, { status: 'removed' }));
  await assertFails(updateDoc(admin, { status: 'approved', displayName: 'Başka ad' }));
  await assertSucceeds(updateDoc(admin, { status: 'rejected' }));
  await assertFails(updateDoc(admin, { status: 'approved' }));
  await assertSucceeds(updateDoc(own, { status: 'pending' }));
  await assertSucceeds(updateDoc(admin, { status: 'approved' }));
  await assertFails(updateDoc(own, { status: 'pending' }));
  await assertFails(updateDoc(own, { status: 'removed' }));
  await assertSucceeds(updateDoc(admin, { status: 'removed' }));
  await assertSucceeds(updateDoc(own, { status: 'pending' }));
  const current = (await getDoc(own)).data();
  assert.equal(current.status, 'pending');
  assert.ok(current.createdAt.isEqual(original.createdAt));
  assert.equal(current.displayName, original.displayName);
});
