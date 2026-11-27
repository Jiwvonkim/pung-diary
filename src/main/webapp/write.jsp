<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.HtmlUtil" %>
<%
    if (session.getAttribute("loginUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<%
    String enteredTitle = (String) request.getAttribute("enteredTitle");
    String enteredContent = (String) request.getAttribute("enteredContent");
    String enteredOpenAt = (String) request.getAttribute("enteredOpenAt");
    String enteredKind = (String) request.getAttribute("enteredKind");
    if (enteredKind == null) {
        enteredKind = request.getParameter("kind");
    }
    boolean diaryMode = "diary".equals(enteredKind);
    String minOpenAt = java.time.LocalDateTime.now().plusMinutes(1)
            .format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));
%>
<c:choose>
    <c:when test="${param.saved == '1' || param.saved == 'diary'}">
        <div class="success-box">
            <c:choose>
                <c:when test="${param.saved == 'diary'}">
                    <img class="bottle-big bottle-float" src="<%= ctx %>/img/pencil.png" alt="">
                    <h3><fmt:message key="write.saved.diary" /></h3>
                    <p><fmt:message key="write.saved.diary.desc" /></p>
                </c:when>
                <c:otherwise>
                    <jsp:include page="hero.jsp" />
                    <h3><fmt:message key="write.saved" /></h3>
                    <p><fmt:message key="write.saved.desc" /></p>
                </c:otherwise>
            </c:choose>
            <a href="<%= ctx %>/list.jsp" class="btn btn-view"><fmt:message key="write.list" /></a>
            <a href="<%= ctx %>/write.jsp" class="btn btn-edit"><fmt:message key="write.again" /></a>
            <a href="<%= ctx %>/index.jsp" class="btn btn-back"><fmt:message key="write.home" /></a>
        </div>
        <script>
        window.onload = function () {
            alert("<c:choose><c:when test="${param.saved == 'diary'}"><fmt:message key='write.saved.diary' /></c:when><c:otherwise><fmt:message key='write.saved' /></c:otherwise></c:choose>");
        };
        </script>
    </c:when>
    <c:otherwise>
        <div class="side-cols"><div class="side-main">
        <h2><fmt:message key="write.title" /></h2>
        <c:if test="${not empty errorKey}">
            <p class="error"><fmt:message key="${errorKey}" /></p>
        </c:if>
        <form id="writeForm" action="writeProc.jsp" method="post" enctype="multipart/form-data" onsubmit="return validateWrite(this);">
            <fieldset class="kind-box">
                <legend><fmt:message key="write.kind" /></legend>
                <label class="inline">
                    <input type="radio" name="kind" value="capsule" <%= diaryMode ? "" : "checked" %> onclick="applyKind()">
                    <fmt:message key="write.kind.capsule" />
                </label>
                <label class="inline">
                    <input type="radio" name="kind" value="diary" <%= diaryMode ? "checked" : "" %> onclick="applyKind()">
                    <fmt:message key="write.kind.diary" />
                </label>
                <p class="hint" id="kindHint"></p>
            </fieldset>
            <label><fmt:message key="write.field.title" />
                <input type="text" name="title" maxlength="200" value="<%= HtmlUtil.escape(enteredTitle) %>">
            </label>
            <label><fmt:message key="write.field.content" />
                <textarea name="content" rows="8"><%= HtmlUtil.escape(enteredContent) %></textarea>
            </label>
            <label id="openAtRow"><fmt:message key="write.field.openAt" />
                <input type="hidden" name="openAt" value="<%= HtmlUtil.escape(enteredOpenAt) %>">
                <span class="openat-picker" id="openAtPicker"></span>
            </label>
            <label><fmt:message key="write.field.files" />
                <input type="file" name="file1">
                <input type="file" name="file2">
                <input type="file" name="file3">
            </label>
            <button type="submit" id="submitBtn"><fmt:message key="write.submit" /></button>
        </form>
        </div>
        <aside class="side-scene">
            <jsp:include page="hero.jsp"><jsp:param name="bottle" value="off" /></jsp:include>
        </aside></div>
        <script src="<%= ctx %>/js/openat.js?v=<%= System.currentTimeMillis() %>"></script>
        <script>
        OpenAtPicker.init(document.getElementById("writeForm").openAt, document.getElementById("openAtPicker"), "<%= minOpenAt %>");
        </script>
        <script>
        var MSG = {
            title: "<fmt:message key='write.error.title' />",
            content: "<fmt:message key='write.error.content' />",
            openAt: "<fmt:message key='write.error.openAt' />",
            past: "<fmt:message key='write.error.openAt.past' />",
            filesize: "<fmt:message key='write.error.filesize' />",
            hintCapsule: "<fmt:message key='write.kind.capsule.hint' />",
            hintDiary: "<fmt:message key='write.kind.diary.hint' />",
            submitCapsule: "<fmt:message key='write.submit' />",
            submitDiary: "<fmt:message key='write.submit.diary' />"
        };
        var MAX_FILE = 10 * 1024 * 1024;

        function currentKind() {
            var radios = document.getElementById("writeForm").querySelectorAll('input[name="kind"]');
            for (var i = 0; i < radios.length; i++) {
                if (radios[i].checked) {
                    return radios[i].value;
                }
            }
            return "capsule";
        }

        function applyKind() {
            var diary = currentKind() === "diary";
            document.getElementById("openAtRow").style.display = diary ? "none" : "";
            document.getElementById("kindHint").textContent = diary ? MSG.hintDiary : MSG.hintCapsule;
            document.getElementById("submitBtn").textContent = diary ? MSG.submitDiary : MSG.submitCapsule;
        }

        function validateWrite(f) {
            var title = f.title.value.trim();
            if (title.length < 1 || title.length > 200) {
                alert(MSG.title);
                f.title.focus();
                return false;
            }
            if (f.content.value.length > 5000) {
                alert(MSG.content);
                f.content.focus();
                return false;
            }
            if (currentKind() === "capsule") {
                if (f.openAt.value === "") {
                    alert(MSG.openAt);
                    f.openAt.focus();
                    return false;
                }
                if (new Date(f.openAt.value).getTime() <= Date.now()) {
                    alert(MSG.past);
                    f.openAt.focus();
                    return false;
                }
            }
            var names = ["file1", "file2", "file3"];
            for (var i = 0; i < names.length; i++) {
                var input = f[names[i]];
                if (input.files.length > 0 && input.files[0].size > MAX_FILE) {
                    alert(MSG.filesize);
                    return false;
                }
            }
            return true;
        }

        applyKind();
        </script>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
