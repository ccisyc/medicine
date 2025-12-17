<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.net.URLDecoder" %>
<!doctype html>
<html>
<head>
    <meta charset="UTF-8">
    <title>登录 - 中药仓库管理</title>
    <style>
        :root {
            --primary-color: #2e7d32;
            --primary-dark: #1b5e20;
            --primary-light: #4caf50;
            --accent-color: #81c784;
            --background: #e8f5e9;
            --surface: #ffffff;
            --text-primary: #1b5e20;
            --text-secondary: #388e3c;
            --error: #d32f2f;
            --success: #388e3c;
            --border: #c8e6c9;
            --shadow: 0 8px 32px rgba(46, 125, 50, 0.15);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Microsoft YaHei', 'SimSun', serif;
            background: linear-gradient(135deg, #e8f5e9 0%, #f1f8e9 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            overflow: hidden;
            position: relative;
        }

        /* 雨滴效果 */
        .rain-container {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
        }

        .rain-drop {
            position: absolute;
            width: 2px;
            height: 15px;
            background: linear-gradient(transparent, var(--accent-color));
            animation: rain-fall linear infinite;
            opacity: 0.6;
        }

        @keyframes rain-fall {
            0% {
                transform: translateY(-100px) rotate(15deg);
                opacity: 0;
            }
            10% {
                opacity: 0.6;
            }
            90% {
                opacity: 0.6;
            }
            100% {
                transform: translateY(100vh) rotate(15deg);
                opacity: 0;
            }
        }

        /* 生长的小草容器 */
        .grass-container {
            position: fixed;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 150px;
            pointer-events: none;
            z-index: 2;
        }

        .grass {
            position: absolute;
            bottom: 0;
            font-size: 2rem;
            animation: grass-grow 4s ease-out forwards;
            opacity: 0;
            transform-origin: bottom;
        }

        @keyframes grass-grow {
            0% {
                transform: scaleY(0) rotate(0deg);
                opacity: 0;
            }
            50% {
                opacity: 0.8;
            }
            100% {
                transform: scaleY(1) rotate(var(--rotate, 0deg));
                opacity: 0.7;
            }
        }

        .login-container, .register-container {
            background: var(--surface);
            padding: 3rem 2.5rem;
            border-radius: 20px;
            box-shadow: var(--shadow);
            width: 100%;
            max-width: 420px;
            position: relative;
            z-index: 10;
            border: 1px solid var(--border);
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
        }

        .login-container::before, .register-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--accent-color), var(--primary-color));
            border-radius: 20px 20px 0 0;
        }

        .login-header, .register-header {
            text-align: center;
            margin-bottom: 2.5rem;
            position: relative;
        }

        .login-header::after, .register-header::after {
            content: '';
            position: absolute;
            bottom: -1rem;
            left: 25%;
            right: 25%;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--accent-color), transparent);
        }

        .login-header h2, .register-header h1 {
            color: var(--text-primary);
            margin-bottom: 0.5rem;
            font-size: 1.8rem;
            font-weight: 600;
            letter-spacing: 2px;
        }

        .login-header p, .register-header p {
            color: var(--text-secondary);
            font-size: 0.95rem;
            font-style: italic;
        }

        /* 用户名上方小草装饰 */
        .grass-decoration {
            display: flex;
            justify-content: center;
            gap: 8px;
            margin-bottom: 1rem;
            height: 24px;
        }

        .grass-decoration span {
            font-size: 1.2rem;
            animation: grass-sway 3s ease-in-out infinite alternate;
            display: inline-block;
        }

        .grass-decoration span:nth-child(1) {
            animation-delay: 0s;
        }

        .grass-decoration span:nth-child(2) {
            animation-delay: 0.5s;
        }

        .grass-decoration span:nth-child(3) {
            animation-delay: 1s;
        }

        .grass-decoration span:nth-child(4) {
            animation-delay: 1.5s;
        }

        @keyframes grass-sway {
            0% {
                transform: rotate(-5deg);
            }
            100% {
                transform: rotate(5deg);
            }
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            color: var(--text-primary);
            font-weight: 500;
            font-size: 0.95rem;
        }

        .form-control {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--border);
            border-radius: 10px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background: var(--surface);
            font-family: inherit;
        }

        .form-control:focus {
            outline: none;
            border-color: var(--accent-color);
            box-shadow: 0 0 0 3px rgba(129, 199, 132, 0.2);
        }

        .form-control::placeholder {
            color: #a5d6a7;
        }

        .btn-login, .btn-register {
            width: 100%;
            padding: 0.85rem;
            background: linear-gradient(135deg, var(--accent-color), var(--primary-color));
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1.1rem;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 0.5rem;
            letter-spacing: 1px;
            position: relative;
            overflow: hidden;
        }

        .btn-login::before, .btn-register::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: left 0.5s;
        }

        .btn-login:hover, .btn-register:hover {
            background: linear-gradient(135deg, var(--primary-color), var(--accent-color));
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(129, 199, 132, 0.4);
        }

        .btn-login:hover::before, .btn-register:hover::before {
            left: 100%;
        }

        .alert {
            padding: 0.75rem 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            border-left: 4px solid;
            font-size: 0.95rem;
            background: rgba(211, 47, 47, 0.05);
            animation: fadeIn 0.5s ease-out;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .alert-error {
            border-color: var(--error);
            color: var(--error);
        }

        .alert-success {
            border-color: var(--success);
            color: var(--success);
            background: rgba(56, 142, 60, 0.05);
        }

        .login-footer, .register-footer {
            text-align: center;
            margin-top: 2rem;
            padding-top: 1.5rem;
            border-top: 1px solid var(--border);
            color: var(--text-secondary);
        }

        .login-footer a, .register-footer a {
            color: var(--accent-color);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s;
            border-bottom: 1px dotted var(--accent-color);
        }

        .login-footer a:hover, .register-footer a:hover {
            color: var(--primary-color);
            border-bottom-style: solid;
        }

        .floating-leaves {
            position: absolute;
            font-size: 1.2rem;
            opacity: 0.3;
            animation: float 6s ease-in-out infinite;
            z-index: 1;
        }

        @keyframes float {
            0%, 100% {
                transform: translateY(0px) rotate(0deg);
            }
            50% {
                transform: translateY(-20px) rotate(180deg);
            }
        }

        @media (max-width: 480px) {
            .login-container, .register-container {
                padding: 2rem 1.5rem;
            }

            .login-header h2, .register-header h1 {
                font-size: 1.5rem;
            }

            .grass {
                font-size: 1.5rem;
            }
        }
    </style>
</head>
<body>
<!-- 雨滴效果 -->
<div class="rain-container" id="rainContainer"></div>

<!-- 生长的小草 -->
<div class="grass-container" id="grassContainer"></div>

<!-- 漂浮的叶子 -->
<div class="floating-leaves" style="top: 20%; left: 10%; animation-delay: 0s;">🍃</div>
<div class="floating-leaves" style="top: 30%; right: 15%; animation-delay: 2s;">🌿</div>
<div class="floating-leaves" style="bottom: 40%; left: 20%; animation-delay: 4s;">🍂</div>

<div class="login-container">
    <div class="login-header">
        <h2>中药仓库管理系统</h2>
        <p>草木生长·药材管理</p>
    </div>

    <%
        // 处理URL参数中的错误信息
        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            try {
                errorParam = URLDecoder.decode(errorParam, "UTF-8");
                out.println("<div class='alert alert-error'>" + errorParam + "</div>");
            } catch (Exception e) {
                out.println("<div class='alert alert-error'>登录失败，请重试</div>");
            }
        }

        // 处理注册成功信息
        if ("1".equals(request.getParameter("registered"))) {
            out.println("<div class='alert alert-success'>注册成功，请登录</div>");
        }

        // 处理登出信息
        String msgParam = request.getParameter("msg");
        if (msgParam != null) {
            try {
                msgParam = URLDecoder.decode(msgParam, "UTF-8");
                out.println("<div class='alert alert-success'>" + msgParam + "</div>");
            } catch (Exception e) {
                // 忽略解码错误
            }
        }
    %>

    <form method="post" action="${pageContext.request.contextPath}/login">
        <!-- 用户名上方小草装饰 -->
        <div class="grass-decoration">
            <span>🌱</span>
            <span>🌿</span>
            <span>🍃</span>
            <span>🌱</span>
        </div>

        <div class="form-group">
            <label>用户名</label>
            <input type="text" name="username" class="form-control" required
                   placeholder="请输入用户名" value="${param.username}"/>
        </div>

        <div class="form-group">
            <label>密码</label>
            <input type="password" name="password" class="form-control" required
                   placeholder="请输入密码"/>
        </div>

        <button type="submit" class="btn-login">登录系统</button>
    </form>

    <div class="login-footer">
        <p>未有账号？ <a href="${pageContext.request.contextPath}/register">注册新账号</a></p>
    </div>
</div>

<script>
    // 创建雨滴
    function createRain() {
        const rainContainer = document.getElementById('rainContainer');
        const rainCount = 50;

        for (let i = 0; i < rainCount; i++) {
            const rainDrop = document.createElement('div');
            rainDrop.className = 'rain-drop';
            rainDrop.style.left = Math.random() * 100 + '%';
            rainDrop.style.animationDelay = Math.random() * 5 + 's';
            rainDrop.style.animationDuration = (1 + Math.random() * 2) + 's';
            rainContainer.appendChild(rainDrop);
        }
    }

    // 创建生长的小草
    function createGrass() {
        const grassContainer = document.getElementById('grassContainer');
        const grassCount = 20;
        const grassTypes = ['🌱', '🌿', '🍃'];

        for (let i = 0; i < grassCount; i++) {
            const grass = document.createElement('div');
            grass.className = 'grass';
            grass.textContent = grassTypes[Math.floor(Math.random() * grassTypes.length)];
            grass.style.left = Math.random() * 100 + '%';
            grass.style.animationDelay = (Math.random() * 3) + 's';
            grass.style.setProperty('--rotate', (Math.random() * 30 - 15) + 'deg');
            grass.style.fontSize = (1 + Math.random() * 1.5) + 'rem';
            grassContainer.appendChild(grass);
        }
    }

    // 表单验证和交互增强
    function enhanceForm() {
        const form = document.querySelector('form');
        const usernameInput = form.querySelector('input[name="username"]');
        const passwordInput = form.querySelector('input[name="password"]');

        // 输入框聚焦效果
        [usernameInput, passwordInput].forEach(input => {
            input.addEventListener('focus', () => {
                input.parentElement.classList.add('focused');
            });
            input.addEventListener('blur', () => {
                input.parentElement.classList.remove('focused');
            });
        });

        // 表单提交加载状态
        form.addEventListener('submit', () => {
            const submitBtn = form.querySelector('button[type="submit"]');
            submitBtn.disabled = true;
            submitBtn.textContent = '登录中...';
        });
    }

    // 初始化效果
    document.addEventListener('DOMContentLoaded', function() {
        createRain();
        createGrass();
        enhanceForm();

        // 每10秒重新创建小草，保持生机勃勃的效果
        setInterval(() => {
            const grassContainer = document.getElementById('grassContainer');
            grassContainer.innerHTML = '';
            createGrass();
        }, 10000);
    });
</script>
</body>
</html>