const MessageSenderScheme = "BotClientJSONAPI://";

let requestCounter = 0;
const pendingToolRequests = new Map<string, { resolve: (result: unknown) => void; reject: (error: Error) => void }>();

export const MessageSender = {
    sendReady() {
        console.log(MessageSenderScheme + "ready");
    },

    sendMessage(message: string) {
        console.log(MessageSenderScheme + "messageBlock?text=" + encodeURIComponent(message));
    },

    sendLog(entry: string) {
        console.log(MessageSenderScheme + "log?entry=" + encodeURIComponent(entry));
    },

    persistMemory(data: Record<string, string>) {
        console.log(MessageSenderScheme + "persistMemory?data=" + encodeURIComponent(JSON.stringify(data)));
    },

    sendToolRequest(tool: string, input: string): Promise<unknown> {
        const requestId = String(requestCounter++);
        console.log(
            MessageSenderScheme +
            "toolRequest?tool=" + tool +
            "&requestId=" + requestId +
            "&input=" + encodeURIComponent(input)
        );
        return new Promise((resolve, reject) => {
            pendingToolRequests.set(requestId, { resolve, reject });
        });
    },
};

(window as any).toolResponse = (params: Record<string, unknown>) => {
    const requestId = params.requestId as string;
    const handlers = pendingToolRequests.get(requestId);
    if (handlers) {
        pendingToolRequests.delete(requestId);
        handlers.resolve(params.result);
    }
};

(window as any).toolErrorResponse = (params: Record<string, unknown>) => {
    const requestId = params.requestId as string;
    const handlers = pendingToolRequests.get(requestId);
    if (handlers) {
        pendingToolRequests.delete(requestId);
        handlers.reject(new Error(params.error as string));
    }
};
