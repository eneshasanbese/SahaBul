@AGENTS.md

## Claude Code'a özel

- Kurallar yukarıda içe aktarılan `AGENTS.md` dosyasındadır; bu dosyaya proje kuralı eklemeyin.
- `/pdd-recorder`, `/wiki-ingest`, `/wiki-query` ve `/wiki-lint` komutları `.claude/commands/` altındadır ve `.agents/skills/` içindeki asıl skill'i okutur. Değişiklik asıl skill'de yapılır.
- Kullanıcının projeyle ilgili kararları kişisel otomatik hafızaya değil `wiki/`'ye yazılır; diğer agent'lar kişisel hafızayı göremez.
