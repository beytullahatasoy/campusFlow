// firestore.rules için izin ve red testleri. Yalnızca bilgisayardaki emülatörde
// çalışır; gerçek Firebase projesine bağlanmaz.
//   cd firestore_tests && npm install && npm test
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayRemove,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  increment,
  runTransaction,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch,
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

test('unknown collections stay closed, even for verified users', async () => {
  await assertFails(getDoc(doc(as('ayse'), 'payments/p1')));
  await assertFails(setDoc(doc(as('ayse'), 'payments/p1'), { a: 1 }));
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
  const guest = env.unauthenticatedContext().firestore();
  await assertSucceeds(getDocs(collection(guest, 'clubs')));
  await assertFails(updateDoc(doc(guest, 'clubs/yazilim'), { contact: 'x' }));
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

// ---- S3: etkinlikler ve favoriler ----

const hours = (n) => Timestamp.fromMillis(Date.now() + n * 3600 * 1000);

const eventData = (changes = {}) => ({
  clubId: 'yazilim', title: 'Flutter Atölyesi', description: 'İlk uygulama',
  category: 'technology', startsAt: hours(24), endsAt: hours(26),
  type: 'physical', venue: 'Lab 1', outdoor: false, speaker: null,
  imageUrl: null, status: 'draft', draftTaskCount: 0, createdAt: serverTimestamp(), ...changes,
});

// Kuralları atlayarak hazır bir etkinlik ekler.
const seedEvent = (id, changes = {}) =>
  env.withSecurityRulesDisabled((context) => setDoc(
    doc(context.firestore(), 'events', id),
    eventData({ status: 'published', createdAt: hours(-48), ...changes }),
  ));

const eventDoc = (uid, id = 'e1') => doc(as(uid), 'events', id);

test('only the assigned manager creates valid drafts', async () => {
  await seedClubs();
  await assertFails(setDoc(eventDoc('ayse'), eventData()));
  await assertFails(setDoc(eventDoc('yoneticiB'), eventData()));
  for (const bad of [
    { status: 'published' },
    { title: 'ab' },
    { endsAt: hours(23) },
    { category: 'muzik' },
    { type: 'online', venue: 'Lab 1' },
    { imageUrl: 'http://example.org/a.png' },
    { createdAt: hours(-1) },
    { kontenjan: 5 },
  ]) {
    await assertFails(setDoc(eventDoc('yoneticiA'), eventData(bad)));
  }
  await assertSucceeds(setDoc(eventDoc('yoneticiA'), eventData()));
  await assertSucceeds(setDoc(eventDoc('yoneticiA', 'e2'),
    eventData({ type: 'online', venue: 'https://example.org/oda' })));
});

test('drafts are hidden; public queries must filter by status', async () => {
  await seedClubs();
  await seedEvent('taslak', { status: 'draft' });
  await seedEvent('yayin');
  await assertFails(getDoc(eventDoc('ayse', 'taslak')));
  await assertFails(getDoc(eventDoc('yoneticiB', 'taslak')));
  await assertSucceeds(getDoc(eventDoc('yoneticiA', 'taslak')));
  await assertSucceeds(getDoc(eventDoc('ayse', 'yayin')));
  const events = (uid) => collection(as(uid), 'events');
  const publicQuery = query(events('ayse'),
    where('status', 'in', ['published', 'cancelled', 'completed']));
  assert.equal((await assertSucceeds(getDocs(publicQuery))).size, 1);
  await assertFails(getDocs(events('ayse')));
  const own = query(events('yoneticiA'), where('clubId', '==', 'yazilim'));
  assert.equal((await assertSucceeds(getDocs(own))).size, 2);
  await assertFails(getDocs(
    query(events('yoneticiB'), where('clubId', '==', 'yazilim'))));
});

test('status moves only along the allowed lifecycle', async () => {
  await seedClubs();
  await seedEvent('e1', { status: 'draft' });
  const own = eventDoc('yoneticiA');
  await assertFails(updateDoc(own, { status: 'completed' }));
  await assertFails(updateDoc(own, { status: 'cancelled' }));
  await assertFails(updateDoc(own, { clubId: 'fotograf' }));
  await assertSucceeds(updateDoc(own, { title: 'Yeni başlık' }));
  await assertFails(updateDoc(eventDoc('yoneticiB'), { status: 'published' }));
  await assertSucceeds(updateDoc(own, { status: 'published' }));
  await assertFails(updateDoc(own, { status: 'draft' }));
  // Bitmemiş etkinlik tamamlanamaz.
  await assertFails(updateDoc(own, { status: 'completed' }));
  await assertSucceeds(updateDoc(own, { venue: 'Lab 2' }));
  await assertFails(updateDoc(own, { endsAt: hours(1) }));
  await assertFails(deleteDoc(own));
  await assertSucceeds(updateDoc(own, { status: 'cancelled' }));
  await assertFails(updateDoc(own, { status: 'published' }));
  await assertFails(updateDoc(own, { title: 'Arşiv değişmez' }));

  await seedEvent('e2', { startsAt: hours(-3), endsAt: hours(-1) });
  await assertSucceeds(updateDoc(eventDoc('yoneticiA', 'e2'), { status: 'completed' }));
  await seedEvent('e3', { status: 'draft', startsAt: hours(-3), endsAt: hours(-1) });
  await assertFails(updateDoc(eventDoc('yoneticiA', 'e3'), { status: 'published' }));
  await assertFails(deleteDoc(eventDoc('yoneticiB', 'e3')));
  await assertSucceeds(deleteDoc(eventDoc('yoneticiA', 'e3')));
});

test('favorites belong only to their owner', async () => {
  const own = doc(as('ayse'), 'users/ayse/favorites/e1');
  const data = { eventId: 'e1', savedAt: serverTimestamp() };
  await assertSucceeds(setDoc(own, data));
  await assertSucceeds(getDocs(collection(as('ayse'), 'users/ayse/favorites')));
  await assertFails(getDocs(collection(as('mehmet'), 'users/ayse/favorites')));
  await assertFails(setDoc(doc(as('mehmet'), 'users/ayse/favorites/e2'),
    { eventId: 'e2', savedAt: serverTimestamp() }));
  await assertFails(setDoc(doc(as('ayse'), 'users/ayse/favorites/e2'), data));
  await assertFails(setDoc(own, { ...data, not: 'x' }));
  await assertSucceeds(deleteDoc(own));
});

// ---- S4: görevler ----

const seedMember = (uid, status = 'approved', clubId = 'yazilim') =>
  env.withSecurityRulesDisabled((context) => setDoc(
    doc(context.firestore(), 'memberships', `${clubId}_${uid}`),
    membership({ clubId, userId: uid, status }),
  ));

const task = (changes = {}) => ({
  eventId: 'e1', clubId: 'yazilim', title: 'Afiş hazırla', description: '',
  assignedTo: 'ayse', dueAt: hours(12), status: 'todo', ...changes,
});
const taskDoc = (uid, id = 't1') => doc(as(uid), 'tasks', id);

test('draft deletion requires a verified empty task count', async () => {
  await seedClubs();
  const db = as('yoneticiA');
  const event = doc(db, 'events/e1');
  const first = doc(db, 'tasks/t1');
  const data = task({ assignedTo: null });
  const change = { draftTaskCount: 1, lastTaskId: 't1' };
  await assertFails(setDoc(event, eventData(change)));
  await assertSucceeds(setDoc(event, eventData()));
  await assertFails(setDoc(first, data));
  await assertFails(writeBatch(db).set(first, data).delete(event).commit());
  await assertFails(updateDoc(event, change));
  await assertFails(writeBatch(db).set(first, data).set(doc(db, 'tasks/t2'), data)
    .update(event, change).commit());
  await assertSucceeds(writeBatch(db).set(first, data).update(event, change).commit());
  await assertFails(deleteDoc(event));
  await assertFails(updateDoc(event, { draftTaskCount: 0 }));
  await assertFails(deleteDoc(first));
  await assertFails(writeBatch(db).delete(first).delete(event).commit());
  await assertFails(writeBatch(db).delete(first)
    .update(event, { draftTaskCount: 0, lastTaskId: 'other' }).commit());
  await assertSucceeds(writeBatch(db).delete(first)
    .update(event, { draftTaskCount: 0 }).commit());
  await assertSucceeds(deleteDoc(event));
});

test('managers assign tasks only to approved members of their own events', async () => {
  await seedClubs();
  await seedEvent('e1');
  await seedMember('ayse');
  await seedMember('mehmet', 'pending');
  await assertFails(setDoc(taskDoc('ayse'), task()));
  await assertFails(setDoc(taskDoc('yoneticiB'), task()));
  await assertFails(setDoc(taskDoc('yoneticiA'), task({ assignedTo: 'mehmet' })));
  await assertFails(setDoc(taskDoc('yoneticiA'), task({ assignedTo: 'yabanci' })));
  await assertFails(setDoc(taskDoc('yoneticiA'), task({ eventId: 'yok' })));
  await assertFails(setDoc(taskDoc('yoneticiB'), task({ clubId: 'fotograf' })));
  await assertFails(setDoc(taskDoc('yoneticiA'), task({ status: 'bitti' })));
  await assertSucceeds(setDoc(taskDoc('yoneticiA'), task()));
  await assertSucceeds(setDoc(taskDoc('yoneticiA', 't2'), task({ assignedTo: null })));
  await assertFails(updateDoc(taskDoc('yoneticiA'), { assignedTo: 'mehmet' }));
  await assertFails(updateDoc(taskDoc('yoneticiA'), { eventId: 'e2' }));
  await assertSucceeds(updateDoc(taskDoc('yoneticiA'), { title: 'Yeni afiş' }));
  await assertFails(deleteDoc(taskDoc('ayse')));
  await assertSucceeds(deleteDoc(taskDoc('yoneticiA', 't2')));
});

test('an assignee changes only the status and loses access with membership', async () => {
  await seedClubs();
  await seedEvent('e1');
  await seedMember('ayse');
  await seedMember('mehmet');
  await assertSucceeds(setDoc(taskDoc('yoneticiA'), task()));
  const mine = (uid) => query(collection(as(uid), 'tasks'),
    where('clubId', '==', 'yazilim'), where('assignedTo', '==', uid));
  assert.equal((await assertSucceeds(getDocs(mine('ayse')))).size, 1);
  await assertFails(getDoc(taskDoc('mehmet')));
  await assertFails(updateDoc(taskDoc('mehmet'), { status: 'done' }));
  await assertFails(updateDoc(taskDoc('ayse'), { title: 'Değişti' }));
  await assertFails(updateDoc(taskDoc('ayse'), { status: 'bitti' }));
  await assertSucceeds(updateDoc(taskDoc('ayse'), { status: 'done' }));
  await seedMember('ayse', 'removed');
  await assertFails(getDoc(taskDoc('ayse')));
  await assertFails(getDocs(mine('ayse')));
  await assertFails(updateDoc(taskDoc('ayse'), { status: 'todo' }));
  // Üyelik bitse de yönetici görevi güncelleyebilir.
  await assertSucceeds(updateDoc(taskDoc('yoneticiA'), { status: 'todo' }));
});

test('tasks of completed or cancelled events are read only for everyone', async () => {
  await seedClubs();
  await seedMember('ayse');
  for (const status of ['completed', 'cancelled']) {
    await seedEvent('e1');
    await env.withSecurityRulesDisabled((context) =>
      setDoc(doc(context.firestore(), 'tasks/t1'), task()));
    await assertSucceeds(updateDoc(taskDoc('ayse'), { status: 'inProgress' }));
    await assertSucceeds(updateDoc(taskDoc('yoneticiA'), { title: 'Yeni afiş' }));
    await seedEvent('e1', { status, startsAt: hours(-3), endsAt: hours(-1) });
    await assertFails(updateDoc(taskDoc('ayse'), { status: 'done' }));
    await assertFails(updateDoc(taskDoc('yoneticiA'), { status: 'done' }));
    await assertFails(setDoc(taskDoc('yoneticiA'), task({ title: 'Değişti' })));
    await assertFails(deleteDoc(taskDoc('yoneticiA')));
    await assertFails(setDoc(taskDoc('yoneticiA', 't2'), task()));
    assert.equal((await assertSucceeds(getDoc(taskDoc('yoneticiA')))).data().status, 'inProgress');
    await assertSucceeds(getDoc(taskDoc('ayse')));
  }
});

test('retrying a task with the same id neither duplicates nor recounts it', async () => {
  await seedClubs();
  const db = as('yoneticiA');
  const event = doc(db, 'events/e1');
  const ref = doc(db, 'tasks/t1');
  await setDoc(event, eventData());
  // TaskService._changeTask ile aynı adımlar.
  const create = () => runTransaction(db, async (tx) => {
    const current = (await tx.get(event)).data();
    if (current.status === 'draft' && current.lastTaskId !== ref.id) {
      tx.update(event, { draftTaskCount: increment(1), lastTaskId: ref.id });
    }
    tx.set(ref, task({ assignedTo: null }));
  });
  await assertSucceeds(create());
  await assertSucceeds(create());
  assert.equal((await getDoc(event)).data().draftTaskCount, 1);
  const saved = await getDocs(query(collection(db, 'tasks'), where('clubId', '==', 'yazilim')));
  assert.equal(saved.size, 1);
});

// ---- S5: kayıt ve yoklama ----

const registration = (changes = {}) => ({
  eventId: 'e1', clubId: 'yazilim', userId: 'ayse', displayName: 'Ayşe Yılmaz',
  attendance: 'unmarked', createdAt: serverTimestamp(), ...changes,
});
const registrationDoc = (uid, id = 'e1_ayse') => doc(as(uid), 'registrations', id);

test('students register only for themselves, once, before the event starts', async () => {
  await seedClubs();
  await createOwn();
  await seedEvent('e1');
  await seedEvent('basladi', { startsAt: hours(-1), endsAt: hours(1) });
  await seedEvent('iptal', { status: 'cancelled' });
  await seedEvent('taslak', { status: 'draft' });
  const own = registrationDoc('ayse');
  await assertFails(setDoc(own, registration({ attendance: 'present' })));
  await assertFails(setDoc(own, registration({ clubId: 'fotograf' })));
  await assertFails(setDoc(own, registration({ displayName: 'Başka ad' })));
  await assertFails(setDoc(registrationDoc('ayse', 'yanlis'), registration()));
  await assertFails(setDoc(registrationDoc('mehmet'), registration()));
  for (const eventId of ['basladi', 'iptal', 'taslak', 'yok']) {
    await assertFails(setDoc(registrationDoc('ayse', `${eventId}_ayse`),
      registration({ eventId })));
  }
  await assertSucceeds(setDoc(own, registration()));
  await assertFails(setDoc(own, registration()));
  await assertFails(updateDoc(own, { attendance: 'present' }));
  await assertFails(deleteDoc(registrationDoc('mehmet')));
  await assertSucceeds(deleteDoc(own));
  await assertSucceeds(setDoc(own, registration()));
});

test('only the assigned manager marks attendance while the event runs', async () => {
  await seedClubs();
  await createOwn();
  await seedEvent('e1');
  await assertSucceeds(setDoc(registrationDoc('ayse'), registration()));
  const admin = registrationDoc('yoneticiA');
  // Başlamadan yoklama alınamaz.
  await assertFails(updateDoc(admin, { attendance: 'present' }));
  await seedEvent('e1', { startsAt: hours(-1), endsAt: hours(1) });
  await assertFails(updateDoc(registrationDoc('yoneticiB'), { attendance: 'present' }));
  await assertFails(updateDoc(registrationDoc('ayse'), { attendance: 'present' }));
  await assertFails(updateDoc(admin, { attendance: 'geç' }));
  await assertFails(updateDoc(admin, { displayName: 'x', attendance: 'present' }));
  await assertSucceeds(updateDoc(admin, { attendance: 'present' }));
  await assertSucceeds(updateDoc(admin, { attendance: 'absent' }));
  // Başladıktan sonra öğrenci kaydını silemez.
  await assertFails(deleteDoc(registrationDoc('ayse')));
  const byEvent = (uid) => query(collection(as(uid), 'registrations'),
    where('clubId', '==', 'yazilim'), where('eventId', '==', 'e1'));
  assert.equal((await assertSucceeds(getDocs(byEvent('yoneticiA')))).size, 1);
  await assertFails(getDocs(byEvent('yoneticiB')));
  await assertFails(getDocs(byEvent('mehmet')));
  await seedEvent('e1', { status: 'completed', startsAt: hours(-3), endsAt: hours(-1) });
  await assertFails(updateDoc(admin, { attendance: 'present' }));
});

// ---- S6: rapor ve takvim planları ----

const report = (changes = {}) => ({
  eventId: 'e1', clubId: 'yazilim', purpose: 'Amaç', activities: 'Çalışma',
  outcomes: 'Çıktı', evaluation: 'İyi', updatedAt: serverTimestamp(), ...changes,
});
const reportDoc = (uid, id = 'e1') => doc(as(uid), 'reports', id);

test('only the assigned manager reports a completed event', async () => {
  await seedClubs();
  await seedEvent('e1');
  await assertFails(setDoc(reportDoc('yoneticiA'), report()));
  await seedEvent('e1', { status: 'completed', startsAt: hours(-3), endsAt: hours(-1) });
  // Rapor yokken yönetici boş belgeyi okuyabilir.
  await assertSucceeds(getDoc(reportDoc('yoneticiA')));
  await assertFails(getDoc(reportDoc('ayse')));
  await assertFails(setDoc(reportDoc('ayse'), report()));
  await assertFails(setDoc(reportDoc('yoneticiB'), report()));
  await assertFails(setDoc(reportDoc('yoneticiB'), report({ clubId: 'fotograf' })));
  await assertFails(setDoc(reportDoc('yoneticiA'), report({ purpose: ' ' })));
  await assertFails(setDoc(reportDoc('yoneticiA'), report({ eventId: 'e2' })));
  await assertSucceeds(setDoc(reportDoc('yoneticiA'), report()));
  await assertSucceeds(setDoc(reportDoc('yoneticiA'), report({ outcomes: 'Yeni' })));
  await assertFails(deleteDoc(reportDoc('yoneticiA')));
});

test('calendar plans and dashboard queries are limited to managed clubs', async () => {
  await seedClubs();
  await seedEvent('e1', { status: 'draft' });
  const plans = (uid, ids) => query(collection(as(uid), 'events'),
    where('clubId', 'in', ids));
  assert.equal((await assertSucceeds(getDocs(plans('yoneticiA', ['yazilim'])))).size, 1);
  await assertFails(getDocs(plans('yoneticiB', ['yazilim'])));
  await assertFails(getDocs(plans('yoneticiA', ['yazilim', 'fotograf'])));
  for (const name of ['tasks', 'registrations', 'memberships']) {
    const byClub = (uid) => query(collection(as(uid), name),
      where('clubId', '==', 'yazilim'));
    await assertSucceeds(getDocs(byClub('yoneticiA')));
    await assertFails(getDocs(byClub('yoneticiB')));
  }
});

// ---- Sistem yöneticisi, başvuru, takip ve bildirim alanları ----

const seedAdmin = () => env.withSecurityRulesDisabled((context) =>
  setDoc(doc(context.firestore(), 'admins/root'), { note: 'console' }));

const clubRequest = (changes = {}) => ({
  userId: 'ayse', displayName: 'Ayşe Yılmaz', email, clubId: null,
  clubName: 'Robotik Topluluğu', category: 'technology',
  description: 'Robot atölyeleri', contact: 'robot@example.org',
  advisorName: 'Dr. Danışman', advisorEmail: 'danisman@example.org',
  status: 'pending', rejectReason: '', createdAt: serverTimestamp(), ...changes,
});
const requestDoc = (uid, id = 'ayse') => doc(as(uid), 'clubRequests', id);
const newClub = (changes = {}) => ({
  name: 'Robotik Topluluğu', category: 'technology', description: 'Robot',
  contact: 'robot@example.org', adminUids: ['ayse'], logoUrl: null, ...changes,
});
const approval = (clubId) => ({
  status: 'approved', clubId, rejectReason: '', decidedAt: serverTimestamp(),
});
const rejection = () => ({
  status: 'rejected', rejectReason: 'Doğrulanamadı',
  decidedAt: serverTimestamp(),
});

test('nobody can make themselves a system admin', async () => {
  await seedAdmin();
  await assertFails(setDoc(doc(as('ayse'), 'admins/ayse'), { a: 1 }));
  await assertFails(setDoc(doc(as('root'), 'admins/ayse'), { a: 1 }));
  await assertSucceeds(getDoc(doc(as('ayse'), 'admins/ayse')));
  await assertFails(getDoc(doc(as('ayse'), 'admins/root')));
});

test('users request presidency for themselves; only admins decide', async () => {
  await seedClubs();
  await seedAdmin();
  await createOwn();
  await assertSucceeds(getDoc(requestDoc('ayse')));
  for (const bad of [
    { status: 'approved' }, { displayName: 'Başka' }, { email: 'x@y.org' },
    { clubId: 'yazilim', clubName: 'Uydurma ad' }, { clubId: 'yok' },
    { advisorEmail: 'gecersiz' }, { advisorName: ' ' },
  ]) {
    await assertFails(setDoc(requestDoc('ayse'), clubRequest(bad)));
  }
  await assertFails(setDoc(requestDoc('mehmet'), clubRequest()));
  await assertSucceeds(setDoc(requestDoc('ayse'), clubRequest()));
  await assertFails(updateDoc(requestDoc('ayse'), approval('yazilim')));
  await assertFails(updateDoc(requestDoc('yoneticiA'), rejection()));
  await assertFails(getDoc(requestDoc('mehmet')));
  await assertFails(getDocs(collection(as('ayse'), 'clubRequests')));
  assert.equal((await assertSucceeds(
    getDocs(collection(as('root'), 'clubRequests')))).size, 1);
  await assertFails(setDoc(doc(as('ayse'), 'clubs/robotik'), newClub()));
  // Topluluk yazılmadan onay verilemez.
  await assertFails(updateDoc(requestDoc('root'), approval('robotik')));
  await assertSucceeds(updateDoc(requestDoc('root'), rejection()));
  await assertSucceeds(setDoc(requestDoc('ayse'), clubRequest()));
});

test('approval and revocation change the club in the same batch', async () => {
  await seedClubs();
  await seedAdmin();
  await createOwn();
  await assertSucceeds(setDoc(requestDoc('ayse'), clubRequest()));
  const db = as('root');
  const approve = writeBatch(db);
  approve.set(doc(db, 'clubs/robotik'), newClub());
  approve.update(doc(db, 'clubRequests/ayse'), approval('robotik'));
  await assertSucceeds(approve.commit());
  await assertSucceeds(updateDoc(doc(as('ayse'), 'clubs/robotik'),
    { contact: 'yeni@example.org' }));
  // Sistem yöneticisi yalnız yönetici listesini değiştirebilir.
  await assertFails(updateDoc(doc(db, 'clubs/robotik'), { name: 'Başka' }));
  await assertFails(setDoc(requestDoc('ayse'), clubRequest()));
  await assertFails(updateDoc(requestDoc('root'), rejection()));
  const revoke = writeBatch(db);
  revoke.update(doc(db, 'clubs/robotik'), { adminUids: arrayRemove('ayse') });
  revoke.update(doc(db, 'clubRequests/ayse'), rejection());
  await assertSucceeds(revoke.commit());
  await assertFails(updateDoc(doc(as('ayse'), 'clubs/robotik'),
    { contact: 'a' }));
});

test('follows and read markers belong only to their owner', async () => {
  await seedClubs();
  const follow = doc(as('ayse'), 'users/ayse/follows/yazilim');
  const data = { clubId: 'yazilim', followedAt: serverTimestamp() };
  await assertSucceeds(setDoc(follow, data));
  await assertFails(setDoc(doc(as('ayse'), 'users/ayse/follows/yok'),
    { ...data, clubId: 'yok' }));
  await assertFails(getDocs(collection(as('mehmet'), 'users/ayse/follows')));
  await assertSucceeds(deleteDoc(follow));
  const seen = doc(as('ayse'), 'users/ayse/meta/notifications');
  await assertSucceeds(setDoc(seen, { seenAt: serverTimestamp() }));
  await assertFails(setDoc(seen, { seenAt: hours(5) }));
  await assertFails(getDoc(doc(as('mehmet'), 'users/ayse/meta/notifications')));
});

test('notification timestamps must come from the server', async () => {
  await seedClubs();
  await createOwn();
  await seedEvent('e1', { status: 'draft' });
  const own = eventDoc('yoneticiA');
  await assertFails(updateDoc(own, { status: 'published', publishedAt: hours(5) }));
  await assertSucceeds(updateDoc(own, {
    status: 'published', publishedAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  }));
  await assertSucceeds(updateDoc(own, {
    status: 'cancelled', updatedAt: serverTimestamp(),
  }));
  await assertSucceeds(setDoc(application('ayse'), membership()));
  const admin = application('yoneticiA');
  await assertFails(updateDoc(admin, { status: 'approved', updatedAt: hours(5) }));
  await assertSucceeds(updateDoc(admin, {
    status: 'approved', updatedAt: serverTimestamp(),
  }));
  await seedEvent('e2');
  await assertSucceeds(setDoc(taskDoc('yoneticiA'),
    task({ eventId: 'e2', assignedAt: serverTimestamp() })));
});

test('guests read only public events and write nothing', async () => {
  await seedClubs();
  await seedEvent('yayin');
  await seedEvent('taslak', { status: 'draft' });
  const guest = env.unauthenticatedContext().firestore();
  const open = query(collection(guest, 'events'),
    where('status', 'in', ['published', 'cancelled', 'completed']));
  assert.equal((await assertSucceeds(getDocs(open))).size, 1);
  await assertFails(getDoc(doc(guest, 'events/taslak')));
  await assertFails(getDocs(collection(guest, 'events')));
  await assertFails(setDoc(doc(guest, 'events/x'), eventData()));
  await assertFails(setDoc(doc(guest, 'registrations/yayin_x'), { a: 1 }));
  for (const path of ['users/ayse', 'memberships/yazilim_ayse', 'tasks/t1']) {
    await assertFails(getDoc(doc(guest, path)));
  }
});

test('membership, draft task, publication, registration and cancellation', async () => {
  await seedClubs();
  await createOwn();
  const manager = as('yoneticiA');
  const student = as('ayse');
  const event = doc(manager, 'events/e1');
  const work = doc(manager, 'tasks/t1');
  const booking = doc(student, 'registrations/e1_ayse');
  await setDoc(application('ayse'), membership());
  await updateDoc(application('yoneticiA'), { status: 'approved' });
  await setDoc(event, eventData());
  await updateDoc(event, { title: 'Yeni etkinlik', updatedAt: serverTimestamp() });
  await runTransaction(manager, async tx => {
    assert.equal((await tx.get(event)).data().status, 'draft');
    tx.update(event, { draftTaskCount: increment(1), lastTaskId: work.id });
    tx.set(work, task({ assignedAt: serverTimestamp() }));
  });
  await updateDoc(taskDoc('ayse'), { status: 'inProgress' });
  await updateDoc(taskDoc('ayse'), { status: 'done' });
  await assertFails(deleteDoc(event));
  await updateDoc(event, { status: 'published', publishedAt: serverTimestamp() });
  await setDoc(doc(student, 'users/ayse/favorites/e1'),
    { eventId: 'e1', savedAt: serverTimestamp() });
  await setDoc(doc(student, 'users/ayse/follows/yazilim'),
    { clubId: 'yazilim', followedAt: serverTimestamp() });
  await setDoc(booking, registration());
  await deleteDoc(booking);
  await setDoc(booking, registration());
  await updateDoc(event, { status: 'cancelled', updatedAt: serverTimestamp() });
  await assertFails(deleteDoc(booking));
  assert.equal((await getDoc(booking)).data().attendance, 'unmarked');
});

test('legacy draft without a count cannot be deleted or reset by a client', async () => {
  await seedClubs();
  const legacy = eventData();
  delete legacy.draftTaskCount;
  await env.withSecurityRulesDisabled(ctx => setDoc(doc(ctx.firestore(), 'events/e1'), legacy));
  const ref = eventDoc('yoneticiA');
  await assertFails(deleteDoc(ref));
  await assertFails(updateDoc(ref, { draftTaskCount: 0 }));
});
