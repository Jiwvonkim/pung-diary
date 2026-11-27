<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.HtmlUtil" %>
<%@ include file="header.jsp" %>
<%
    String savedId = "";
    boolean hasSaved = false;
    Cookie[] cookies = request.getCookies();
    if (cookies != null) {
        for (Cookie c : cookies) {
            if ("savedId".equals(c.getName())) {
                savedId = c.getValue();
                hasSaved = true;
            }
        }
    }
    String enteredId = request.getParameter("username");
    if (enteredId != null) {
        savedId = enteredId;
    }
%>
<h2><fmt:message key="login.title" /></h2>
<c:if test="${param.joined == '1'}">
    <p class="notice"><fmt:message key="login.joined" /></p>
</c:if>
<c:if test="${not empty errorKey}">
    <p class="error"><fmt:message key="${errorKey}" /></p>
</c:if>
<form action="loginProc.jsp" method="post" onsubmit="return validateLogin(this);">
    <label><fmt:message key="login.username" />
        <input type="text" name="username" value="<%= HtmlUtil.escape(savedId) %>">
    </label>
    <label><fmt:message key="login.password" />
        <input type="password" name="password">
    </label>
    <label>
        <input type="checkbox" name="saveId" value="on" <%= hasSaved ? "checked" : "" %>> <fmt:message key="login.saveId" />
    </label>
    <button type="submit"><fmt:message key="login.submit" /></button>
</form>
<script>
var MSG = {
    username: "<fmt:message key='login.js.username' />",
    password: "<fmt:message key='login.js.password' />"
};
function validateLogin(f) {
    if (f.username.value.trim() === "") {
        alert(MSG.username);
        f.username.focus();
        return false;
    }
    if (f.password.value === "") {
        alert(MSG.password);
        f.password.focus();
        return false;
    }
    return true;
}
</script>
<%@ include file="footer.jsp" %>