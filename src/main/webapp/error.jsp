<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ page import="util.HtmlUtil" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%
    String lang = "ko";
    Cookie[] errCookies = request.getCookies();
    if (errCookies != null) {
        for (Cookie ec : errCookies) {
            if ("lang".equals(ec.getName()) && ("ko".equals(ec.getValue()) || "en".equals(ec.getValue()))) {
                lang = ec.getValue();
            }
        }
    }
    pageContext.setAttribute("lang", lang);
%>
<fmt:setLocale value="${lang}" />
<fmt:setBundle basename="messages" />
<!DOCTYPE html>
<html lang="${lang}">
<head>
<meta charset="UTF-8">
<title><fmt:message key="error.title" /></title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<main>
    <h2><fmt:message key="error.title" /></h2>
    <p><fmt:message key="error.desc" /></p>
    <% if (exception != null) { %>
        <p><fmt:message key="error.type" /> : <%= HtmlUtil.escape(exception.getClass().getName()) %></p>
        <p><fmt:message key="error.message" /> : <%= HtmlUtil.escape(exception.getMessage()) %></p>
    <% } %>
    <p style="font-size:12px;"><%= config.getServletName() %> / <%= page.getClass().getSimpleName() %></p>
    <p><a href="<%= request.getContextPath() %>/index.jsp"><fmt:message key="error.home" /></a></p>
</main>
</body>
</html>