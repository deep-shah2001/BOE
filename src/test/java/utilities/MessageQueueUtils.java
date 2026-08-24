package utilities;

import java.util.ArrayDeque;
import java.util.Queue;

public class MessageQueueUtils {

    private static final Queue<String> queue = new ArrayDeque<>();

    public static void sendMessage(String message) {
        queue.offer(message);
    }

    public static String receiveMessage() {
        return queue.poll();
    }

    public static int getQueueSize() {
        return queue.size();
    }

    public static void clearQueue() {
        queue.clear();
    }
}