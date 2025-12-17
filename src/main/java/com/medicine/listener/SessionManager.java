package com.medicine.listener;

import javax.servlet.http.HttpSession;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

public class SessionManager {

    // username -> session
    private static final Map<String, HttpSession> USER_SESSION_MAP = new ConcurrentHashMap<>();

    /**
     * 单点登录核心：绑定用户和 Session
     */
    public static synchronized void bindUserSession(String username, HttpSession newSession) {
        HttpSession oldSession = USER_SESSION_MAP.get(username);

        if (oldSession != null && oldSession != newSession) {
            try {
                // ⭐ 标记被踢
                oldSession.setAttribute("kickout", true);
                oldSession.invalidate();
            } catch (IllegalStateException ignored) {
            }
        }

        USER_SESSION_MAP.put(username, newSession);
    }

    /**
     * Session 销毁时清理
     */
    public static void removeSession(HttpSession session) {
        USER_SESSION_MAP.entrySet().removeIf(e -> e.getValue() == session);
    }
}
