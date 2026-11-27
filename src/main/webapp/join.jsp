<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.HtmlUtil" %>
<%@ include file="header.jsp" %>
<%
    String enteredId = request.getParameter("username");
    String enteredNick = request.getParameter("nickname");
%>
<h2><fmt:message key="join.title" /></h2>
<c:if test="${not empty errorKey}">
    <p class="error"><fmt:message key="${errorKey}" /></p>
</c:if>
<form action="joinProc.jsp" method="post" onsubmit="return validateJoin(this);">
    <label><fmt:message key="join.username" />
        <input type="text" name="username" value="<%= HtmlUtil.escape(enteredId) %>">
    </label>
    <label><fmt:message key="join.password" />
        <input type="password" name="password">
    </label>
    <label><fmt:message key="join.password2" />
        <input type="password" name="password2">
    </label>
    <label><fmt:message key="join.nickname" />
        <input type="text" name="nickname" value="<%= HtmlUtil.escape(enteredNick) %>">
    </label>
    <button type="submit"><fmt:message key="join.submit" /></button>
</form>
<script>
var MSG = {
    username: "<fmt:message key='join.error.username' />",
    password: "<fmt:message key='join.error.password' />",
    password2: "<fmt:message key='join.error.password2' />",
    nickname: "<fmt:message key='join.error.nickname' />"
};
function validateJoin(f) {
    if (!/^[a-zA-Z0-9]{4,20}$/.test(f.username.value)) {
        alert(MSG.username);
        f.username.focus();
        return false;
    }
    if (f.password.value.length < 4 || f.password.value.length > 20) {
        alert(MSG.password);
        f.password.focus();
        return false;
    }
    if (f.password.value !== f.password2.value) {
        alert(MSG.password2);
        f.password2.focus();
        return false;
    }
    var nick = f.nickname.value.trim();
    if (nick.length < 2 || nick.length > 20) {
        alert(MSG.nickname);
        f.nickname.focus();
        return false;
    }
    return true;
}
</script>
<%@ include file="footer.jsp" %>