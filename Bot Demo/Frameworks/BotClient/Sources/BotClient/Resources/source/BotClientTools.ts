import { betaZodTool } from "@anthropic-ai/sdk/helpers/beta/zod";
import { z } from "zod";
import { MessageSender } from "./BotClientWebAPI";

export const userActionTool = betaZodTool({
  name: "userAction",
  description: "Presents the user with a list of suggested follow-up actions displayed as tappable chips below the text input. Call this whenever you want to offer the user a set of natural next steps or clarifying choices. Each choice has a short displayText label and a botPrompt that is sent as the next message if the user taps it.",
  inputSchema: z.object({
    choices: z
      .array(
        z.object({
          displayText: z.string().describe("Short label shown on the tappable chip."),
          botPrompt: z.string().describe("Full message sent as the next prompt when the user taps this choice."),
        })
      )
      .min(1)
      .max(4),
  }),
  run: async (input) => {
    const result = await MessageSender.sendToolRequest("userAction", JSON.stringify(input));
    return JSON.stringify(result);
  },
});

export const navigationTool = betaZodTool({
  name: "navigate_to_section",
  description: `Navigates the user to a section of the app. Returns a result with requestedSection, resultingSection, and an optional changeReason. If resultingSection differs from requestedSection, the app redirected (e.g. a locked tutorial → paywall opened) — acknowledge this in your response. Available sections:
- home: The home dashboard
- moves: Browse the move catalog
- tutorials: Browse move tutorials
- goals: View active and achieved goals
- set_goal: Set a new move goal
- profile: View the user's profile and plan
- paywall: Open the premium upgrade screen`,
  inputSchema: z.object({
    section: z.enum([
      "home",
      "moves",
      "tutorials",
      "goals",
      "set_goal",
      "profile",
      "paywall",
    ]),
  }),
  run: async (input) => {
    const result = await MessageSender.sendToolRequest("navigation", JSON.stringify(input));
    return JSON.stringify(result);
  },
});

export const moveStatTool = betaZodTool({
  name: "move_stat",
  description: "Returns the user's best logged stat for a given parkour move.",
  inputSchema: z.object({
    move: z.enum([
      "catLeap",
      "precisionJump",
      "kongVault",
      "dashVault",
      "underbar",
      "wallRun",
      "parkourRoll",
      "railBalance",
    ]),
  }),
  run: async (input) => {
    const result = await MessageSender.sendToolRequest("metric", JSON.stringify({ name: input.move }));
    return JSON.stringify(result);
  },
});
