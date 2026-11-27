<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("loginUser") != null) {
        response.sendRedirect(request.getContextPath() + "/home.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<jsp:include page="hero.jsp" />
<h2><fmt:message key="app.title" /></h2>
<p><fmt:message key="index.desc" /></p>
<c:choose>
    <c:when test="${empty sessionScope.loginUser}">
        <p><fmt:message key="index.guest" /></p>
        <p>
            <a href="<%= ctx %>/login.jsp"><fmt:message key="nav.login" /></a> |
            <a href="<%= ctx %>/join.jsp"><fmt:message key="nav.join" /></a>
        </p>
    </c:when>
    <c:otherwise>
        <jsp:useBean id="loginUser" class="dto.UserDTO" scope="session" />
        <p>
            <fmt:message key="index.welcome.prefix" /> <c:out value="${sessionScope.loginUser.nickname}" /><fmt:message key="index.welcome.suffix" />
            (<fmt:message key="index.userid" />: <jsp:getProperty name="loginUser" property="username" />)
        </p>
    </c:otherwise>
</c:choose>
<p><fmt:message key="index.today" /> : <% out.println(new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date())); %></p>
<%@ include file="footer.jsp" %>