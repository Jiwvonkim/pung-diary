<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<span class="nav-icons">
    <button type="button" class="nav-ib" id="navMenuBtn" aria-label="<fmt:message key='nav.menu' />">
        <svg width="22" height="18" viewBox="0 0 22 18" aria-hidden="true"><rect y="1" width="22" height="3" fill="#3B2A25"/><rect y="7.5" width="22" height="3" fill="#3B2A25"/><rect y="14" width="22" height="3" fill="#3B2A25"/></svg>
    </button>
    <a class="nav-ib" href="<%= request.getContextPath() %>/settings.jsp" aria-label="<fmt:message key='nav.settings' />" title="<fmt:message key='nav.settings' />">
        <svg width="26" height="26" viewBox="-13 -13 26 26" aria-hidden="true"><circle r="8" fill="none" stroke="#3B2A25" stroke-width="5" stroke-dasharray="3.1 3.1"/><circle r="6.5" fill="#F4FAFE" stroke="#3B2A25" stroke-width="2.5"/><circle r="2.5" fill="#3B2A25"/></svg>
    </a>
    <div class="nav-menu" id="navMenu" style="display:none">
        <div class="nav-hello"><fmt:message key="nav.hello.prefix" /><c:out value="${sessionScope.loginUser.nickname}" /><fmt:message key="nav.hello.suffix" /></div>
        <a href="<%= request.getContextPath() %>/home.jsp"><fmt:message key="nav.home" /></a>
        <a href="<%= request.getContextPath() %>/write.jsp"><fmt:message key="nav.write" /></a>
        <a href="<%= request.getContextPath() %>/list.jsp"><fmt:message key="nav.list" /></a>
        <a href="<%= request.getContextPath() %>/logout.jsp"><fmt:message key="nav.logout" /></a>
    </div>
</span>
<script>
(function () {
    var btn = document.getElementById("navMenuBtn");
    var menu = document.getElementById("navMenu");
    btn.addEventListener("click", function (e) {
        e.stopPropagation();
        menu.style.display = (menu.style.display === "block") ? "none" : "block";
    });
    document.addEventListener("click", function () { menu.style.display = "none"; });
})();
</script>
