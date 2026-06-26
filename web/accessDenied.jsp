<%-- 
    Document   : accessDenied
    Created on : 17 May 2026, 11:06:54 PM
    Author     : haziq
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Access Denied</title>

    <style>
        body{
            font-family: Arial;
            text-align:center;
            margin-top:100px;
        }

        h1{
            color:red;
        }

        a{
            text-decoration:none;
            color:blue;
        }
    </style>
</head>
<body>

    <h1>ACCESS DENIED</h1>

    <p>
        You do not have permission to access this page.
    </p>

    <a href="${pageContext.request.contextPath}/login.jsp">
        Back to Login
    </a>

</body>
</html>
