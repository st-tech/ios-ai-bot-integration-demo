import Anthropic from "@anthropic-ai/sdk";
import { MessageSender } from "./BotClientWebAPI";
import { moveStatTool, navigationTool, userActionTool } from "./BotClientTools";
import { memoryStore, makeMemoryTool } from "./BotClientMemory";
import basePrompt from "./prompts/base.md";

interface ActiveGoal {
  subject: string;
  goalType: string;
  goalValue: string;
}

interface BotContext {
  userName: string;
  userAge: string;
  userGender: string;
  appStartDate: string;
  numberOfSessions: string;
  lastSessionDate: string;
  planType: "free" | "premium";
  accessibleFeatures: string[];
  upgradeableFeatures: string[];
  numberOfGoals: string;
  numberOfAchievedGoals: string;
  activeGoals: ActiveGoal[];
  preferredLanguage: string;
}

const BASE_SYSTEM_PROMPT = basePrompt;

function buildUserContextSection(context: BotContext): string {
  const accessibleList = context.accessibleFeatures.length > 0
    ? context.accessibleFeatures.map((f) => `- ${f}`).join("\n")
    : "- Basic training tracking";

  const upgradeableList = context.upgradeableFeatures.length > 0
    ? context.upgradeableFeatures.map((f) => `- ${f}`).join("\n")
    : "- All features are currently accessible";

  const goalSection = context.activeGoals.length > 0
    ? context.activeGoals.map((g) => `- ${g.subject}: ${g.goalType} to ${g.goalValue}`).join("\n")
    : "- No active goals set";

  return `## Current User
Name: ${context.userName}
Age: ${context.userAge}
Gender: ${context.userGender}
Training since: ${context.appStartDate}
Total sessions: ${context.numberOfSessions}
Last session: ${context.lastSessionDate}
Preferred language: ${context.preferredLanguage}

## Features Accessible on Current Plan
${accessibleList}

## Features Available with a Premium Upgrade
${upgradeableList}

## Goals
Total goals: ${context.numberOfGoals}
Achieved goals: ${context.numberOfAchievedGoals}
Active goals:
${goalSection}`;
}

class BotClient {
  private client: Anthropic;
  private conversationHistory: Anthropic.MessageParam[] = [];
  private systemPrompt: string = BASE_SYSTEM_PROMPT;
  private context: BotContext | null = null;
  private readonly memoryTool = makeMemoryTool();

  constructor(apiKey: string) {
    this.client = new Anthropic({ apiKey, dangerouslyAllowBrowser: true });
  }

  start(context: BotContext) {
    this.context = context;
    this.systemPrompt = `${BASE_SYSTEM_PROMPT}\n\n${buildUserContextSection(context)}`;

    this.conversationHistory.push({
      role: "user",
      content: "[session started]",
    });
    MessageSender.sendLog("system prompt: " + this.systemPrompt);
    MessageSender.sendLog("start conversation: " + this.conversationHistory);
    this.runCompletion();
  }

  async handleUserPrompt(params: Record<string, unknown> = {}) {
    const message = params.prompt as string;
    this.conversationHistory.push({ role: "user", content: message });
    await this.runCompletion();
  }

  sessionCompleted(params: Record<string, unknown>) {
    if (!this.context) return;
    this.context = {
      ...this.context,
      numberOfSessions: params.numberOfSessions as string,
      lastSessionDate: params.lastSessionDate as string,
    };
    this.systemPrompt = `${BASE_SYSTEM_PROMPT}\n\n${buildUserContextSection(this.context)}`;
    this.conversationHistory.push({ role: "user", content: "[session completed]" });
    MessageSender.sendLog("sessionCompleted — updated system prompt: " + this.systemPrompt);
    this.runCompletion();
  }

  goalUpdated(params: Record<string, unknown>) {
    if (!this.context) return;
    this.context = {
      ...this.context,
      numberOfGoals: params.numberOfGoals as string,
      numberOfAchievedGoals: params.numberOfAchievedGoals as string,
      activeGoals: params.activeGoals as ActiveGoal[],
    };
    this.systemPrompt = `${BASE_SYSTEM_PROMPT}\n\n${buildUserContextSection(this.context)}`;
    this.conversationHistory.push({ role: "user", content: "[goal set]" });
    MessageSender.sendLog("goalUpdated — updated system prompt: " + this.systemPrompt);
    this.runCompletion();
  }

  goalAchieved(params: Record<string, unknown>) {
    if (!this.context) return;
    this.context = {
      ...this.context,
      numberOfGoals: params.numberOfGoals as string,
      numberOfAchievedGoals: params.numberOfAchievedGoals as string,
      activeGoals: params.activeGoals as ActiveGoal[],
    };
    this.systemPrompt = `${BASE_SYSTEM_PROMPT}\n\n${buildUserContextSection(this.context)}`;
    this.conversationHistory.push({ role: "user", content: "[goal achieved]" });
    MessageSender.sendLog("goalAchieved — updated system prompt: " + this.systemPrompt);
    this.runCompletion();
  }

  private async runCompletion() {
    const runner = this.client.beta.messages.toolRunner({
      model: "claude-opus-4-8",
      max_tokens: 1024,
      system: this.systemPrompt,
      tools: [moveStatTool, navigationTool, userActionTool, this.memoryTool],
      messages: this.conversationHistory,
    });

    const finalMessage = await runner;

    // runner.params.messages is the full exchange maintained by BetaToolRunner —
    // it includes every tool_use and tool_result turn, not just the final text.
    // Without this, the model sees a history with no tool calls and stops using them.
    this.conversationHistory = runner.params.messages as Anthropic.MessageParam[];

    const textBlocks = finalMessage.content.filter((b) => b.type === "text");
    for (const block of textBlocks) {
      MessageSender.sendMessage((block as Anthropic.TextBlock).text);
    }
  }
}

const bot = new BotClient((window as any).__ANTHROPIC_API_KEY__);

(window as any).start = (params: Record<string, unknown>) => {
  MessageSender.sendLog("window.start called with: " + JSON.stringify(params));

  bot.start(params);
};

(window as any).sendPrompt = (params: Record<string, unknown>) => {
  bot.handleUserPrompt(params);
};

(window as any).sessionCompleted = (params: Record<string, unknown>) => {
  MessageSender.sendLog("window.sessionCompleted called with: " + JSON.stringify(params));
  bot.sessionCompleted(params);
};

(window as any).loadMemory = (params: Record<string, unknown>) => {
  memoryStore.load(params.data as Record<string, string>);
};

(window as any).goalUpdated = (params: Record<string, unknown>) => {
  MessageSender.sendLog("window.goalUpdated called with: " + JSON.stringify(params));
  bot.goalUpdated(params);
};

(window as any).goalAchieved = (params: Record<string, unknown>) => {
  MessageSender.sendLog("window.goalAchieved called with: " + JSON.stringify(params));
  bot.goalAchieved(params);
};

MessageSender.sendReady();
