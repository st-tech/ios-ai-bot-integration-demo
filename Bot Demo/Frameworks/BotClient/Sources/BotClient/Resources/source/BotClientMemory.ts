import { betaMemoryTool } from "@anthropic-ai/sdk/helpers/beta/memory";
import { MessageSender } from "./BotClientWebAPI";

class MemoryStore {
  private files: Map<string, string> = new Map();

  load(data: Record<string, string>) {
    this.files = new Map(Object.entries(data));
  }

  view(path: string): string {
    if (path === "/" || path === "") {
      return [...this.files.keys()].join("\n") || "(empty)";
    }
    const content = this.files.get(path);
    if (content === undefined) throw new Error(`File not found: ${path}`);
    return content;
  }

  create(path: string, text: string): string {
    this.files.set(path, text);
    this.persist();
    return `Created ${path}`;
  }

  strReplace(path: string, oldStr: string, newStr: string): string {
    const content = this.files.get(path);
    if (content === undefined) throw new Error(`File not found: ${path}`);
    if (!content.includes(oldStr)) throw new Error(`String not found in ${path}`);
    this.files.set(path, content.replace(oldStr, newStr));
    this.persist();
    return `Updated ${path}`;
  }

  insert(path: string, line: number, text: string): string {
    const lines = (this.files.get(path) ?? "").split("\n");
    lines.splice(line, 0, text);
    this.files.set(path, lines.join("\n"));
    this.persist();
    return `Inserted into ${path}`;
  }

  delete(path: string): string {
    if (!this.files.has(path)) throw new Error(`File not found: ${path}`);
    this.files.delete(path);
    this.persist();
    return `Deleted ${path}`;
  }

  rename(oldPath: string, newPath: string): string {
    const content = this.files.get(oldPath);
    if (content === undefined) throw new Error(`File not found: ${oldPath}`);
    this.files.delete(oldPath);
    this.files.set(newPath, content);
    this.persist();
    return `Renamed ${oldPath} to ${newPath}`;
  }

  private persist() {
    MessageSender.persistMemory(Object.fromEntries(this.files));
  }
}

export const memoryStore = new MemoryStore();

export function makeMemoryTool() {
  return betaMemoryTool({
    view:        (cmd) => memoryStore.view(cmd.path),
    create:      (cmd) => memoryStore.create(cmd.path, cmd.file_text),
    str_replace: (cmd) => memoryStore.strReplace(cmd.path, cmd.old_str, cmd.new_str),
    insert:      (cmd) => memoryStore.insert(cmd.path, cmd.insert_line, cmd.insert_text),
    delete:      (cmd) => memoryStore.delete(cmd.path),
    rename:      (cmd) => memoryStore.rename(cmd.old_path, cmd.new_path),
  });
}
