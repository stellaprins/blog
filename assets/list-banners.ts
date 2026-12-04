const folder = "assets/banners";

const names = [...Deno.readDirSync(folder)]
  .map((file) => file.name)
  .filter((name) => name.endsWith(".png"))
  .sort();

Deno.writeTextFileSync(`${folder}/banners.json`, JSON.stringify(names));
