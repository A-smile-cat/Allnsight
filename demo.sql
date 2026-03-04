/*
 Navicat Premium Data Transfer

 Source Server         : DreamHouse
 Source Server Type    : MySQL
 Source Server Version : 90001 (9.0.1)
 Source Host           : localhost:3306
 Source Schema         : demo

 Target Server Type    : MySQL
 Target Server Version : 90001 (9.0.1)
 File Encoding         : 65001

 Date: 11/05/2025 19:08:31
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for articles
-- ----------------------------
DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles`  (
  `article_id` int NOT NULL AUTO_INCREMENT,
  `author_id` int NOT NULL,
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `content_html` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `content_md` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `is_public` tinyint NULL DEFAULT NULL,
  `article_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `abstractt` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`article_id`) USING BTREE,
  INDEX `user_id`(`author_id` ASC) USING BTREE,
  CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`author_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of articles
-- ----------------------------
INSERT INTO `articles` VALUES (1, 1, '平台使用说明', '<h1><a id=\"_0\"></a>一级标题</h1>\n<p>这是一段文字</p>\n', '# 一级标题\n这是一段文字', 1, '2025-05-06 13:12:48', '这是一个摘要');
INSERT INTO `articles` VALUES (2, 2, '系统公告', NULL, NULL, 1, '2025-05-07 15:08:55', '无');
INSERT INTO `articles` VALUES (4, 2, '测试22', NULL, NULL, 0, '2025-05-07 15:49:24', '无');
INSERT INTO `articles` VALUES (5, 1, '前端安全性分析', '<h2><a id=\"_0\"></a>前端校验安全性分析</h2>\n<p>这样的判断逻辑存在一定的安全风险，容易被绕过。原因如下：</p>\n<ol>\n<li>前端验证易被绕过 ：由于验证逻辑在前端实现，恶意用户可以通过浏览器开发者工具修改 canEdit 变量的值，或者直接调用保存文章的接口，绕过前端的验证逻辑。</li>\n<li>URL 参数易被篡改 ： author_id 是通过 URL 参数传递的，恶意用户可以修改 URL 中的参数，从而绕过权限验证。<br />\n为了提高安全性，建议在后端进行权限验证。在保存文章的接口中，检查当前用户的 ID 是否与文章的作者 ID 一致，如果不一致则拒绝保存请求。这样可以有效防止恶意用户绕过前端验证。</li>\n</ol>\n<p>攻击者是有可能改变传给后端的当前用户 ID 与文章作者 ID 这两个参数的。在您提供的代码里，<code>saveArticle</code> 方法直接接收前端传递的 <code>Articles</code> 对象，并没有对当前用户 ID 和文章作者 ID 进行额外的验证和校验，这就存在安全风险。</p>\n<h3><a id=\"_9\"></a>攻击场景</h3>\n<p>攻击者可以通过构造恶意请求，修改请求体中的当前用户 ID 和文章作者 ID 参数，从而达到越权操作的目的，比如以其他用户的身份保存文章。</p>\n<h3><a id=\"_12\"></a>解决方案</h3>\n<p>为了防止这种情况发生，后端应该从安全的认证信息中获取当前用户的 ID，而不是直接信任前端传递过来的参数。假设您使用的是 Spring Security 进行身份认证，下面是修改后的代码示例：</p>\n<pre><code class=\"lang-java:/path/to/your/ControllerClass.java\">// ... existing code ...\nimport org.springframework.security.core.context.SecurityContextHolder;\nimport org.springframework.security.core.userdetails.UserDetails;\n\n@PostMapping(&quot;/saveArticle&quot;) \npublic Result saveArticle(@RequestBody Articles articles){ \n    // 从安全上下文获取当前用户的信息\n    Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();\n    String username;\n    if (principal instanceof UserDetails) {\n        username = ((UserDetails) principal).getUsername();\n    } else {\n        username = principal.toString();\n    }\n    // 假设通过用户名可以获取用户 ID，这里需要根据实际情况实现\n    Long currentUserId = getUserIdByUsername(username); \n    // 设置文章的作者 ID 为当前用户的 ID\n    articles.setAuthorId(currentUserId); \n\n    int f = articleService.saveArticle(articles); \n    if(f == 1){ \n        return ResultFactory.buildSuccessResult(&quot;保存成功&quot;); \n    }else{ \n        return ResultFactory.buildFailResult(&quot;保存失败&quot;); \n    } \n}\n\n// 根据用户名获取用户 ID 的方法，需要根据实际情况实现\nprivate Long getUserIdByUsername(String username) {\n    // 这里需要实现从数据库或其他数据源中根据用户名获取用户 ID 的逻辑\n    return null;\n}\n// ... existing code ...\n</code></pre>\n<p>通过上述修改，文章的作者 ID 会从安全的认证信息中获取，而不是直接使用前端传递的参数，从而避免攻击者修改这两个关键参数。</p>\n<h2><a id=\"Session_53\"></a>防范措施（使用Session）</h2>\n<p>使用 Session 进行身份认证是可以实现的，下面分别从后端（以 Java Spring Boot 为例）和前端（以您当前使用的 Vue 项目为例）说明如何实现。</p>\n<h3><a id=\"Java_Spring_Boot_57\"></a>后端（Java Spring Boot）</h3>\n<p>Spring Boot 本身支持 Session 管理，结合 Spring Security 可以方便地实现基于 Session 的身份认证。</p>\n<h4><a id=\"1__60\"></a>1. 添加依赖</h4>\n<p>在 <code>pom.xml</code> 中添加 Spring Security 依赖：</p>\n<pre><div class=\"hljs\"><code class=\"lang-xml\"><span class=\"hljs-tag\">&lt;<span class=\"hljs-name\">dependencies</span>&gt;</span>\n    <span class=\"hljs-comment\">&lt;!-- Spring Security --&gt;</span>\n    <span class=\"hljs-tag\">&lt;<span class=\"hljs-name\">dependency</span>&gt;</span>\n        <span class=\"hljs-tag\">&lt;<span class=\"hljs-name\">groupId</span>&gt;</span>org.springframework.boot<span class=\"hljs-tag\">&lt;/<span class=\"hljs-name\">groupId</span>&gt;</span>\n        <span class=\"hljs-tag\">&lt;<span class=\"hljs-name\">artifactId</span>&gt;</span>spring-boot-starter-security<span class=\"hljs-tag\">&lt;/<span class=\"hljs-name\">artifactId</span>&gt;</span>\n    <span class=\"hljs-tag\">&lt;/<span class=\"hljs-name\">dependency</span>&gt;</span>\n<span class=\"hljs-tag\">&lt;/<span class=\"hljs-name\">dependencies</span>&gt;</span>\n</code></div></pre>\n<h4><a id=\"2__Spring_Security_72\"></a>2. 配置 Spring Security</h4>\n<p>创建一个配置类来配置 Spring Security：</p>\n<pre><code class=\"lang-java:/path/to/your/SecurityConfig.java\">import org.springframework.context.annotation.Bean;\nimport org.springframework.context.annotation.Configuration;\nimport org.springframework.security.config.annotation.web.builders.HttpSecurity;\nimport org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;\nimport org.springframework.security.web.SecurityFilterChain;\n\n@Configuration\n@EnableWebSecurity\npublic class SecurityConfig {\n\n    @Bean\n    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {\n        http\n            .authorizeHttpRequests(auth -&gt; auth\n                .requestMatchers(&quot;/login&quot;).permitAll()\n                .anyRequest().authenticated()\n            )\n            .formLogin(form -&gt; form\n                .loginPage(&quot;/login&quot;)\n                .defaultSuccessUrl(&quot;/home&quot;)\n                .permitAll()\n            )\n            .logout(logout -&gt; logout\n                .permitAll()\n            )\n            .sessionManagement(session -&gt; session\n                .maximumSessions(1) // 限制每个用户只能有一个会话\n            );\n        return http.build();\n    }\n}\n</code></pre>\n<h4><a id=\"3__108\"></a>3. 登录接口</h4>\n<p>创建一个登录接口，Spring Security 会自动处理登录逻辑：</p>\n<pre><code class=\"lang-java:/path/to/your/LoginController.java\">import org.springframework.stereotype.Controller;\nimport org.springframework.web.bind.annotation.GetMapping;\nimport org.springframework.web.bind.annotation.PostMapping;\n\n@Controller\npublic class LoginController {\n\n    @GetMapping(&quot;/login&quot;)\n    public String login() {\n        return &quot;login&quot;;\n    }\n\n    @PostMapping(&quot;/login&quot;)\n    public String processLogin() {\n        return &quot;redirect:/home&quot;;\n    }\n}\n</code></pre>\n<h3><a id=\"Vue_130\"></a>前端（Vue）</h3>\n<p>在 Vue 项目中，需要处理登录请求并保存会话信息。</p>\n<h4><a id=\"1__133\"></a>1. 登录请求</h4>\n<p>在 <code>src/api/login.js</code> 中添加登录请求：</p>\n<pre><code class=\"lang-javascript:c:/Users/smilecat/IdeaProjects/demo-Vue/src/api/login.js\">// ... existing code ...\nexport default {\n    // 登录请求\n    login(credentials) {\n        return axios.post(\'/login\', credentials);\n    }\n}\n// ... existing code ...\n</code></pre>\n<h4><a id=\"2__146\"></a>2. 登录组件</h4>\n<p>在登录组件中调用登录接口：</p>\n<pre><code class=\"lang-vue:c:/Users/smilecat/IdeaProjects/demo-Vue/src/views/login.vue\">&lt;template&gt;\n    &lt;div&gt;\n        &lt;h1&gt;登录&lt;/h1&gt;\n        &lt;form @submit.prevent=&quot;handleLogin&quot;&gt;\n            &lt;input v-model=&quot;username&quot; placeholder=&quot;用户名&quot; /&gt;\n            &lt;input v-model=&quot;password&quot; type=&quot;password&quot; placeholder=&quot;密码&quot; /&gt;\n            &lt;button type=&quot;submit&quot;&gt;登录&lt;/button&gt;\n        &lt;/form&gt;\n    &lt;/div&gt;\n&lt;/template&gt;\n\n&lt;script setup&gt;\nimport { ref } from \'vue\';\nimport api from \'@/api/login.js\';\nimport { useRouter } from \'vue-router\';\n\nconst username = ref(\'\');\nconst password = ref(\'\');\nconst router = useRouter();\n\nconst handleLogin = async () =&gt; {\n    try {\n        await api.login({ username: username.value, password: password.value });\n        router.push(\'/home\');\n    } catch (error) {\n        console.error(\'登录失败:\', error);\n    }\n};\n&lt;/script&gt;\n</code></pre>\n<h3><a id=\"_180\"></a>总结</h3>\n<p>通过上述步骤，您可以在后端使用 Spring Boot 和 Spring Security 实现基于 Session 的身份认证，在前端使用 Vue 处理登录请求和会话管理。需要注意的是，Session 认证通常在同域环境下使用，如果是跨域请求，可能需要额外的配置。</p>\n', '## 前端校验安全性分析\n这样的判断逻辑存在一定的安全风险，容易被绕过。原因如下：\n\n1. 前端验证易被绕过 ：由于验证逻辑在前端实现，恶意用户可以通过浏览器开发者工具修改 canEdit 变量的值，或者直接调用保存文章的接口，绕过前端的验证逻辑。\n2. URL 参数易被篡改 ： author_id 是通过 URL 参数传递的，恶意用户可以修改 URL 中的参数，从而绕过权限验证。\n为了提高安全性，建议在后端进行权限验证。在保存文章的接口中，检查当前用户的 ID 是否与文章的作者 ID 一致，如果不一致则拒绝保存请求。这样可以有效防止恶意用户绕过前端验证。\n\n攻击者是有可能改变传给后端的当前用户 ID 与文章作者 ID 这两个参数的。在您提供的代码里，`saveArticle` 方法直接接收前端传递的 `Articles` 对象，并没有对当前用户 ID 和文章作者 ID 进行额外的验证和校验，这就存在安全风险。\n\n### 攻击场景\n攻击者可以通过构造恶意请求，修改请求体中的当前用户 ID 和文章作者 ID 参数，从而达到越权操作的目的，比如以其他用户的身份保存文章。\n\n### 解决方案\n为了防止这种情况发生，后端应该从安全的认证信息中获取当前用户的 ID，而不是直接信任前端传递过来的参数。假设您使用的是 Spring Security 进行身份认证，下面是修改后的代码示例：\n\n```java:/path/to/your/ControllerClass.java\n// ... existing code ...\nimport org.springframework.security.core.context.SecurityContextHolder;\nimport org.springframework.security.core.userdetails.UserDetails;\n\n@PostMapping(\"/saveArticle\") \npublic Result saveArticle(@RequestBody Articles articles){ \n    // 从安全上下文获取当前用户的信息\n    Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();\n    String username;\n    if (principal instanceof UserDetails) {\n        username = ((UserDetails) principal).getUsername();\n    } else {\n        username = principal.toString();\n    }\n    // 假设通过用户名可以获取用户 ID，这里需要根据实际情况实现\n    Long currentUserId = getUserIdByUsername(username); \n    // 设置文章的作者 ID 为当前用户的 ID\n    articles.setAuthorId(currentUserId); \n\n    int f = articleService.saveArticle(articles); \n    if(f == 1){ \n        return ResultFactory.buildSuccessResult(\"保存成功\"); \n    }else{ \n        return ResultFactory.buildFailResult(\"保存失败\"); \n    } \n}\n\n// 根据用户名获取用户 ID 的方法，需要根据实际情况实现\nprivate Long getUserIdByUsername(String username) {\n    // 这里需要实现从数据库或其他数据源中根据用户名获取用户 ID 的逻辑\n    return null;\n}\n// ... existing code ...\n```\n\n通过上述修改，文章的作者 ID 会从安全的认证信息中获取，而不是直接使用前端传递的参数，从而避免攻击者修改这两个关键参数。\n\n## 防范措施（使用Session）\n          \n使用 Session 进行身份认证是可以实现的，下面分别从后端（以 Java Spring Boot 为例）和前端（以您当前使用的 Vue 项目为例）说明如何实现。\n\n### 后端（Java Spring Boot）\nSpring Boot 本身支持 Session 管理，结合 Spring Security 可以方便地实现基于 Session 的身份认证。\n\n#### 1. 添加依赖\n在 `pom.xml` 中添加 Spring Security 依赖：\n```xml\n<dependencies>\n    <!-- Spring Security -->\n    <dependency>\n        <groupId>org.springframework.boot</groupId>\n        <artifactId>spring-boot-starter-security</artifactId>\n    </dependency>\n</dependencies>\n```\n\n#### 2. 配置 Spring Security\n创建一个配置类来配置 Spring Security：\n```java:/path/to/your/SecurityConfig.java\nimport org.springframework.context.annotation.Bean;\nimport org.springframework.context.annotation.Configuration;\nimport org.springframework.security.config.annotation.web.builders.HttpSecurity;\nimport org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;\nimport org.springframework.security.web.SecurityFilterChain;\n\n@Configuration\n@EnableWebSecurity\npublic class SecurityConfig {\n\n    @Bean\n    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {\n        http\n            .authorizeHttpRequests(auth -> auth\n                .requestMatchers(\"/login\").permitAll()\n                .anyRequest().authenticated()\n            )\n            .formLogin(form -> form\n                .loginPage(\"/login\")\n                .defaultSuccessUrl(\"/home\")\n                .permitAll()\n            )\n            .logout(logout -> logout\n                .permitAll()\n            )\n            .sessionManagement(session -> session\n                .maximumSessions(1) // 限制每个用户只能有一个会话\n            );\n        return http.build();\n    }\n}\n```\n\n#### 3. 登录接口\n创建一个登录接口，Spring Security 会自动处理登录逻辑：\n```java:/path/to/your/LoginController.java\nimport org.springframework.stereotype.Controller;\nimport org.springframework.web.bind.annotation.GetMapping;\nimport org.springframework.web.bind.annotation.PostMapping;\n\n@Controller\npublic class LoginController {\n\n    @GetMapping(\"/login\")\n    public String login() {\n        return \"login\";\n    }\n\n    @PostMapping(\"/login\")\n    public String processLogin() {\n        return \"redirect:/home\";\n    }\n}\n```\n\n### 前端（Vue）\n在 Vue 项目中，需要处理登录请求并保存会话信息。\n\n#### 1. 登录请求\n在 `src/api/login.js` 中添加登录请求：\n```javascript:c:/Users/smilecat/IdeaProjects/demo-Vue/src/api/login.js\n// ... existing code ...\nexport default {\n    // 登录请求\n    login(credentials) {\n        return axios.post(\'/login\', credentials);\n    }\n}\n// ... existing code ...\n```\n\n#### 2. 登录组件\n在登录组件中调用登录接口：\n```vue:c:/Users/smilecat/IdeaProjects/demo-Vue/src/views/login.vue\n<template>\n    <div>\n        <h1>登录</h1>\n        <form @submit.prevent=\"handleLogin\">\n            <input v-model=\"username\" placeholder=\"用户名\" />\n            <input v-model=\"password\" type=\"password\" placeholder=\"密码\" />\n            <button type=\"submit\">登录</button>\n        </form>\n    </div>\n</template>\n\n<script setup>\nimport { ref } from \'vue\';\nimport api from \'@/api/login.js\';\nimport { useRouter } from \'vue-router\';\n\nconst username = ref(\'\');\nconst password = ref(\'\');\nconst router = useRouter();\n\nconst handleLogin = async () => {\n    try {\n        await api.login({ username: username.value, password: password.value });\n        router.push(\'/home\');\n    } catch (error) {\n        console.error(\'登录失败:\', error);\n    }\n};\n</script>\n```\n\n### 总结\n通过上述步骤，您可以在后端使用 Spring Boot 和 Spring Security 实现基于 Session 的身份认证，在前端使用 Vue 处理登录请求和会话管理。需要注意的是，Session 认证通常在同域环境下使用，如果是跨域请求，可能需要额外的配置。 \n\n        \n\n        ', 0, '2025-05-07 09:58:20', NULL);
INSERT INTO `articles` VALUES (6, 1, 'vue3 路由跳转新页面并传递参数与获取参数', '<h3><a id=\"useRouter__0\"></a>打开新标签页面传递参数（useRouter ）</h3>\n<pre><div class=\"hljs\"><code class=\"lang-java\"><span class=\"hljs-keyword\">import</span> { useRouter } from <span class=\"hljs-string\">&#x27;vue-router&#x27;</span>\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">uRouter</span> <span class=\"hljs-operator\">=</span> useRouter()\n<span class=\"hljs-type\">let</span> <span class=\"hljs-variable\">page</span> <span class=\"hljs-operator\">=</span> uRouter.resolve({\n          path:<span class=\"hljs-string\">&#x27;/mapRollerShutter&#x27;</span>,\n          query:{\n            type:<span class=\"hljs-string\">&#x27;Split&#x27;</span>,\n            key:<span class=\"hljs-number\">1</span>\n          }\n        })\n window.open(page.href,<span class=\"hljs-string\">&#x27;_blank&#x27;</span>)\n</code></div></pre>\n<h3><a id=\"useRoute__13\"></a>页面接收（useRoute ）</h3>\n<pre><div class=\"hljs\"><code class=\"lang-java\"><span class=\"hljs-keyword\">import</span> { useRoute } from <span class=\"hljs-string\">&#x27;vue-router&#x27;</span>\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">uRoute</span> <span class=\"hljs-operator\">=</span> useRoute()\n\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">key</span> <span class=\"hljs-operator\">=</span> ref()\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">source</span> <span class=\"hljs-operator\">=</span> ref()\n\nonMounted(() =&gt; {\nkey.value = parseInt(uRouter.query.key)\nsource.value = uRoute.query.type\n})\n</code></div></pre>\n<p>补充：不创建新标签页传参</p>\n<pre><div class=\"hljs\"><code class=\"lang-java\"><span class=\"hljs-keyword\">import</span> { useRouter } from <span class=\"hljs-string\">&quot;vue-router&quot;</span>\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">uRouter</span> <span class=\"hljs-operator\">=</span> useRouter()\nuRouter .push({\n		path:<span class=\"hljs-string\">&#x27;/mapRollerShutter&#x27;</span>,\n		query:{\n			type:<span class=\"hljs-string\">&#x27;Split&#x27;</span>,\n            key:<span class=\"hljs-number\">1</span>\n            }\n	})\n	\n</code></div></pre>\n<p>parmas的形式传参需在路由处定义</p>\n<pre><div class=\"hljs\"><code class=\"lang-java\"><span class=\"hljs-comment\">//路由（跟？非必传，没有则必传）</span>\npath: <span class=\"hljs-string\">&quot;/mapRollerShutter/:type/:key?&quot;</span>,\n\n<span class=\"hljs-comment\">//跳转</span>\n<span class=\"hljs-keyword\">import</span> { useRouter } from <span class=\"hljs-string\">&quot;vue-router&quot;</span>\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">uRouter</span> <span class=\"hljs-operator\">=</span> useRouter()\nuRouter .push({\n		path:<span class=\"hljs-string\">&#x27;/mapRollerShutter&#x27;</span>,\n		params:{\n			type:<span class=\"hljs-string\">&#x27;Split&#x27;</span>,\n            key:<span class=\"hljs-number\">1</span>\n            }\n	})\n\n<span class=\"hljs-comment\">//接收</span>\n<span class=\"hljs-keyword\">import</span> { useRoute } from <span class=\"hljs-string\">&#x27;vue-router&#x27;</span>\n<span class=\"hljs-type\">const</span> <span class=\"hljs-variable\">uRoute</span> <span class=\"hljs-operator\">=</span> useRoute()\nconsole.log( uRoute.params)\n</code></div></pre>\n<p>————————————————</p>\n<p>版权声明：本文为博主原创文章，遵循 CC 4.0 BY-SA 版权协议，转载请附上原文出处链接和本声明。</p>\n<p>原文链接：https://blog.csdn.net/Anlittlecat/article/details/140323942</p>\n', '### 打开新标签页面传递参数（useRouter ）\n```java\nimport { useRouter } from \'vue-router\'\nconst uRouter = useRouter()\nlet page = uRouter.resolve({\n          path:\'/mapRollerShutter\',\n          query:{\n            type:\'Split\',\n            key:1\n          }\n        })\n window.open(page.href,\'_blank\')\n```\n### 页面接收（useRoute ）\n```java\nimport { useRoute } from \'vue-router\'\nconst uRoute = useRoute()\n\nconst key = ref()\nconst source = ref()\n\nonMounted(() => {\nkey.value = parseInt(uRouter.query.key)\nsource.value = uRoute.query.type\n})\n```\n补充：不创建新标签页传参\n```java\nimport { useRouter } from \"vue-router\"\nconst uRouter = useRouter()\nuRouter .push({\n		path:\'/mapRollerShutter\',\n		query:{\n			type:\'Split\',\n            key:1\n            }\n	})\n	\n```\nparmas的形式传参需在路由处定义\n```java\n//路由（跟？非必传，没有则必传）\npath: \"/mapRollerShutter/:type/:key?\",\n\n//跳转\nimport { useRouter } from \"vue-router\"\nconst uRouter = useRouter()\nuRouter .push({\n		path:\'/mapRollerShutter\',\n		params:{\n			type:\'Split\',\n            key:1\n            }\n	})\n\n//接收\nimport { useRoute } from \'vue-router\'\nconst uRoute = useRoute()\nconsole.log( uRoute.params)\n```\n————————————————\n\n版权声明：本文为博主原创文章，遵循 CC 4.0 BY-SA 版权协议，转载请附上原文出处链接和本声明。\n                        \n原文链接：https://blog.csdn.net/Anlittlecat/article/details/140323942\n', 0, '2025-05-07 10:08:33', NULL);

-- ----------------------------
-- Table structure for datasets
-- ----------------------------
DROP TABLE IF EXISTS `datasets`;
CREATE TABLE `datasets`  (
  `dataset_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `storage_path` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `status` enum('new','uploading','uploaded','training','trained','error','upload_failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY (`dataset_id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `datasets_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of datasets
-- ----------------------------
INSERT INTO `datasets` VALUES (7, 1, '遥感影像数据集1', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746943374614-test.zip', 'f868a25bac0dca34d343725b2bd9f00f6bb8904e3a19381d1e7d55159ab6d7a2', '2025-05-05 12:39:58', '建筑物遥感影像', 'uploaded');
INSERT INTO `datasets` VALUES (8, 2, 'test', NULL, NULL, '2025-05-09 20:29:17', NULL, 'new');
INSERT INTO `datasets` VALUES (9, 1, '遥感影像数据集2', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746943374614-test.zip', 'f868a25bac0dca34d343725b2bd9f00f6bb8904e3a19381d1e7d55159ab6d7a2', '2025-05-10 03:20:01', '水体分割训练数据集', 'trained');
INSERT INTO `datasets` VALUES (10, 1, '遥感影像数据集3', NULL, NULL, '2025-05-11 06:05:55', '道路遥感影像数据', 'new');

-- ----------------------------
-- Table structure for menus
-- ----------------------------
DROP TABLE IF EXISTS `menus`;
CREATE TABLE `menus`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `path` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `name_des` varchar(6) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `component` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `parent_id` int NULL DEFAULT NULL,
  `icon_cls` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of menus
-- ----------------------------
INSERT INTO `menus` VALUES (1, '/admin', 'Admin', '个人中心', 'AdminIndex', 0, 'HomeFilled');
INSERT INTO `menus` VALUES (2, '/admin/person/personInfo', 'PersonInfo', '个人信息管理', 'person/personInfo', 13, 'Edit');
INSERT INTO `menus` VALUES (3, '/admin/person/password', 'PasswordChange', '密码修改', 'person/password', 13, 'Lock');
INSERT INTO `menus` VALUES (4, '/admin', 'User', '系统管理', 'AdminIndex', 0, 'User');
INSERT INTO `menus` VALUES (5, '/admin/user/userManage', 'UserManage', '用户管理', 'user/userManage', 4, 'UserFilled');
INSERT INTO `menus` VALUES (6, '/admin/user/roleManage', 'RoleManage', '角色管理', 'user/roleManage', 4, 'Avatar');
INSERT INTO `menus` VALUES (7, '/admin/modelManage', 'FileManage', '模型管理', 'FileManage', 1, 'Tools');
INSERT INTO `menus` VALUES (8, '/admin/datasetManage', 'DatasetManage', '数据集管理', 'DatasetManage', 1, 'Document');
INSERT INTO `menus` VALUES (9, '/admin/articleManage', 'ArticleManage', '文章管理', 'ArticleManage', 1, 'Notebook');
INSERT INTO `menus` VALUES (10, '/admin', 'PicProcess', '图像处理', 'AdminIndex', 0, 'Picture');
INSERT INTO `menus` VALUES (11, '/admin/picProcess/classfiy', 'PicClassfiy', '图像分类', 'pic/classify', 10, 'PictureFilled');
INSERT INTO `menus` VALUES (12, '/admin/picProcess/segment', 'PicSegment', '图像分割', 'pic/segment', 10, 'PictureRounded');
INSERT INTO `menus` VALUES (13, '/admin', 'Person', '个人中心', 'AdminIndex', 0, 'HomeFilled');
INSERT INTO `menus` VALUES (14, '/admin/trainingtaskManage', 'TrainingTask', '模型训练', 'TrainingTasksManage', 1, 'Platform');

-- ----------------------------
-- Table structure for models
-- ----------------------------
DROP TABLE IF EXISTS `models`;
CREATE TABLE `models`  (
  `model_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `model_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `type` enum('classification','segmentation') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `storage_path` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `file_hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `source` enum('upload','train') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'upload',
  `model_des` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `is_public` tinyint NULL DEFAULT 0,
  PRIMARY KEY (`model_id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `models_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 27 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of models
-- ----------------------------
INSERT INTO `models` VALUES (21, 1, 'VGG16预训练模型_ImageNet数据集', 'classification', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882419314-vgg16-cls.pth', '397923af8e79cdbb6a7127f12361acd7a2f83e06b05044ddf496e83de57a5bf0', '2025-05-10 13:07:09', 'upload', '', 1);
INSERT INTO `models` VALUES (22, 1, 'ResNet50预训练模型_ImageNet-1k', 'classification', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882469414-resnet50-11ad3fa6-cls.pth', '11ad3fa62ca79e40addfd354a8ec4b7c75143b3038b8d2a807fbc68deab379ca', '2025-05-10 13:07:51', 'upload', '', 1);
INSERT INTO `models` VALUES (23, 1, 'MobileNetV3_轻量级分类模型', 'classification', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882491531-mobilenet_v3_cls.pth', '047dcff4addef86ea5bc2eff13c9614dc11f47ab1160d0a71a25e7db994f4e1f', '2025-05-10 13:08:12', 'upload', '', 1);
INSERT INTO `models` VALUES (24, 1, '水体卫星图分割FCN模型', 'segmentation', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882509254-best_fcn_river-seg.pth', '3af5af35a735be307cdae659c05ed0bcc10d7186dcb1e99a7d4e8170428094de', '2025-05-10 13:08:31', 'train', '', 1);
INSERT INTO `models` VALUES (25, 1, 'Unet预训练模型_ Resnet50主干网络', 'segmentation', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882529935-resnet50-0676ba61-seg.pth', '3af5af35a735be307cdae659c05ed0bcc10d7186dcb1e99a7d4e8170428094de', '2025-05-10 13:08:51', 'upload', '', 1);
INSERT INTO `models` VALUES (26, 1, 'DeepLabv3预训练模型_resnet50', 'segmentation', 'C:\\Users\\smilecat\\IdeaProjects\\AIInsight/SharedData/ModelFiles/1746882542746-deeplabv3_resnet50_coco-cd0a2569-seg.pth', '3af5af35a735be307cdae659c05ed0bcc10d7186dcb1e99a7d4e8170428094de', '2025-05-10 13:09:03', 'upload', '', 1);

-- ----------------------------
-- Table structure for role_menu
-- ----------------------------
DROP TABLE IF EXISTS `role_menu`;
CREATE TABLE `role_menu`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `rid` int NULL DEFAULT NULL,
  `mid` int NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `rid`(`rid` ASC) USING BTREE,
  INDEX `mid`(`mid` ASC) USING BTREE,
  CONSTRAINT `role_menu_ibfk_1` FOREIGN KEY (`rid`) REFERENCES `roles` (`role_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `role_menu_ibfk_2` FOREIGN KEY (`mid`) REFERENCES `menus` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 77 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of role_menu
-- ----------------------------
INSERT INTO `role_menu` VALUES (19, 12, 7);
INSERT INTO `role_menu` VALUES (20, 12, 8);
INSERT INTO `role_menu` VALUES (21, 12, 9);
INSERT INTO `role_menu` VALUES (22, 12, 13);
INSERT INTO `role_menu` VALUES (23, 12, 2);
INSERT INTO `role_menu` VALUES (24, 12, 3);
INSERT INTO `role_menu` VALUES (25, 12, 1);
INSERT INTO `role_menu` VALUES (35, 2, 7);
INSERT INTO `role_menu` VALUES (36, 2, 8);
INSERT INTO `role_menu` VALUES (37, 2, 9);
INSERT INTO `role_menu` VALUES (38, 2, 10);
INSERT INTO `role_menu` VALUES (39, 2, 11);
INSERT INTO `role_menu` VALUES (40, 2, 12);
INSERT INTO `role_menu` VALUES (41, 2, 13);
INSERT INTO `role_menu` VALUES (42, 2, 2);
INSERT INTO `role_menu` VALUES (43, 2, 3);
INSERT INTO `role_menu` VALUES (44, 2, 14);
INSERT INTO `role_menu` VALUES (45, 2, 1);
INSERT INTO `role_menu` VALUES (46, 1, 4);
INSERT INTO `role_menu` VALUES (47, 1, 5);
INSERT INTO `role_menu` VALUES (48, 1, 6);
INSERT INTO `role_menu` VALUES (49, 1, 7);
INSERT INTO `role_menu` VALUES (50, 1, 8);
INSERT INTO `role_menu` VALUES (51, 1, 9);
INSERT INTO `role_menu` VALUES (52, 1, 10);
INSERT INTO `role_menu` VALUES (53, 1, 11);
INSERT INTO `role_menu` VALUES (54, 1, 12);
INSERT INTO `role_menu` VALUES (55, 1, 13);
INSERT INTO `role_menu` VALUES (56, 1, 2);
INSERT INTO `role_menu` VALUES (57, 1, 3);
INSERT INTO `role_menu` VALUES (58, 1, 14);
INSERT INTO `role_menu` VALUES (59, 1, 1);
INSERT INTO `role_menu` VALUES (60, 3, 8);
INSERT INTO `role_menu` VALUES (61, 3, 9);
INSERT INTO `role_menu` VALUES (62, 3, 10);
INSERT INTO `role_menu` VALUES (63, 3, 11);
INSERT INTO `role_menu` VALUES (64, 3, 12);
INSERT INTO `role_menu` VALUES (65, 3, 13);
INSERT INTO `role_menu` VALUES (66, 3, 2);
INSERT INTO `role_menu` VALUES (67, 3, 3);
INSERT INTO `role_menu` VALUES (68, 3, 1);
INSERT INTO `role_menu` VALUES (73, 9, 13);
INSERT INTO `role_menu` VALUES (74, 9, 2);
INSERT INTO `role_menu` VALUES (75, 9, 3);
INSERT INTO `role_menu` VALUES (76, 9, 1);

-- ----------------------------
-- Table structure for roles
-- ----------------------------
DROP TABLE IF EXISTS `roles`;
CREATE TABLE `roles`  (
  `role_id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`role_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of roles
-- ----------------------------
INSERT INTO `roles` VALUES (1, '系统管理员', '系统管理员');
INSERT INTO `roles` VALUES (2, '机构用户', '机构用户可以上传模型，可以进行模型训练');
INSERT INTO `roles` VALUES (3, '个人用户', '个人用户仅可以使用图像处理、文章管理等有限功能');
INSERT INTO `roles` VALUES (9, '游客', '游客不可使用系统后台的所有功能');
INSERT INTO `roles` VALUES (12, '内容管理员', '');

-- ----------------------------
-- Table structure for trainingtasks
-- ----------------------------
DROP TABLE IF EXISTS `trainingtasks`;
CREATE TABLE `trainingtasks`  (
  `task_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `dataset_id` int NOT NULL,
  `task_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `epochs` int NOT NULL,
  `batch_size` int NOT NULL,
  `learning_rate` float NOT NULL,
  `status` enum('queued','training','completed','error') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `accuracy` float NULL DEFAULT NULL,
  `loss` float NULL DEFAULT NULL,
  `model_id` int NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `task_des` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `task_type` enum('classification','segmentation') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  PRIMARY KEY (`task_id`) USING BTREE,
  INDEX `dataset_id`(`dataset_id` ASC) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  INDEX `model_id`(`model_id` ASC) USING BTREE,
  CONSTRAINT `trainingtasks_ibfk_1` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `trainingtasks_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `trainingtasks_ibfk_3` FOREIGN KEY (`model_id`) REFERENCES `models` (`model_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of trainingtasks
-- ----------------------------

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `account_id` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `username` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户名(昵称)',
  `password` char(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `phone` char(11) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系方式(电话号码)',
  `region` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '省市区',
  `address` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '地址',
  `gender` enum('男','女','保密') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '保密' COMMENT '性别',
  `birthday` date NULL DEFAULT NULL COMMENT '生日(x月x日格式)',
  `role_id` int NULL DEFAULT 3 COMMENT '角色(数字)',
  `email` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '电子邮箱',
  `salt` char(24) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL,
  `status` enum('1','0','2') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC) USING BTREE,
  UNIQUE INDEX `uk_account_id`(`account_id` ASC) USING BTREE,
  UNIQUE INDEX `uk_email`(`email` ASC) USING BTREE,
  INDEX `role_id`(`role_id` ASC) USING BTREE,
  CONSTRAINT `user_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, '10000001', 'admin', '89ba39590e52e2b3d56f613e95ab84d1', '13153488621', '37 3702 370211', '山东科技大学', '女', '2004-06-01', 1, '706610741@qq.com', 'BiKlgExYLwdDcitZcpSn1g==', '0');
INSERT INTO `user` VALUES (2, '10000002', '机构用户1', 'd1daac958a4c76512497cf95ba76153f', '', NULL, NULL, '保密', NULL, 2, '2976377647@qq.com', 'nyFR3tT0DefksEXk1aCkXA==', '0');
INSERT INTO `user` VALUES (4, '10000004', 'test2', '12816e1f8369eeb10220cb415d38d5c2', '13177889900', NULL, NULL, '保密', NULL, 3, '11111@a.com', '+qZfqT4UFOFhWuz0bQz0zA==', '0');
INSERT INTO `user` VALUES (5, '10000005', 'test3', 'eaad4cd9637fc067c5ce0b8591d78f29', '', NULL, NULL, '保密', NULL, 1, '11111222@a.com', 'gz7vYUlADVJMrPlThprdoQ==', '2');
INSERT INTO `user` VALUES (6, '10000006', 'user1', '02c92c6fd9464271ad445db0a7baec08', '', NULL, NULL, '保密', NULL, 2, '23@a.com', 'L63V95znBiZ5UOHPQlfesA==', '0');
INSERT INTO `user` VALUES (8, '10000008', '13153488621@163.com', '13f863173965bd196e4700ca09b08220', NULL, NULL, NULL, '保密', NULL, 3, '13153488621@163.com', 'RmXhmYN5AesTkSfPv3agfw==', '0');

SET FOREIGN_KEY_CHECKS = 1;
