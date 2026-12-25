String turkishSearchKey(String value) =>
    value.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
