<%@ page pageEncoding="UTF-8" errorPage="/error.jsp" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%!
    // 방문자 수를 1 증가시키고 현재 값을 반환 (선언문)
    private int increaseVisitor(jakarta.servlet.ServletContext app) {
        synchronized (app) {
            Integer current = (Integer) app.getAttribute("visitorCount");
            int next = (current == null) ? 1 : current + 1;
            app.setAttribute("visitorCount", next);
            return next;
        }
    }
%>
<%
    String ctx = request.getContextPath();

    // 언어: 쿠키 값(ko/en), 없으면 ko
    String lang = "ko";
    Cookie[] headerCookies = request.getCookies();
    if (headerCookies != null) {
        for (Cookie hc : headerCookies) {
            if ("lang".equals(hc.getName()) && ("ko".equals(hc.getValue()) || "en".equals(hc.getValue()))) {
                lang = hc.getValue();
            }
        }
    }
    pageContext.setAttribute("lang", lang);

    // 세션당 한 번만 방문자 수 증가
    if (session.getAttribute("visited") == null) {
        increaseVisitor(application);
        session.setAttribute("visited", Boolean.TRUE);
    }
%>
<fmt:setLocale value="${lang}" />
<fmt:setBundle basename="messages" />
<!DOCTYPE html>
<html lang="${lang}">
<head>
<meta charset="UTF-8">
<title><fmt:message key="app.title" /></title>
<link rel="stylesheet" href="<%= ctx %>/css/style.css?v=<%= System.currentTimeMillis() %>">
</head>
<body>
<header>
    <a class="logo" href="<%= ctx %>/index.jsp"><fmt:message key="app.title" /></a>
    <nav>
        <c:choose>
            <c:when test="${empty sessionScope.loginUser}">
                <a href="<%= ctx %>/login.jsp"><fmt:message key="nav.login" /></a>
                <a href="<%= ctx %>/join.jsp"><fmt:message key="nav.join" /></a>
            </c:when>
            <c:otherwise>
                <%@ include file="navmenu.jsp" %>
            </c:otherwise>
        </c:choose>
        <form action="<%= ctx %>/lang.jsp" method="get" style="display:inline; margin-left:16px;">
            <select name="lang" onchange="this.form.submit()">
                <option value="ko" ${lang == 'ko' ? 'selected' : ''}>한국어</option>
                <option value="en" ${lang == 'en' ? 'selected' : ''}>English</option>
            </select>
        </form>
    </nav>
</header>
<main>