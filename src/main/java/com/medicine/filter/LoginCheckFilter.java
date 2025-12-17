package com.medicine.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Set;

@WebFilter("/*")
public class LoginCheckFilter implements Filter {

    private static final Set<String> WHITE_LIST = Set.of(
            "/login", "/register", "/css/", "/js/", "/images/"
    );

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String uri = req.getRequestURI();

        // 放行白名单
        for (String allow : WHITE_LIST) {
            if (uri.contains(allow)) {
                chain.doFilter(request, response);
                return;
            }
        }

        HttpSession session = req.getSession(false);

        chain.doFilter(request, response);
    }
}
