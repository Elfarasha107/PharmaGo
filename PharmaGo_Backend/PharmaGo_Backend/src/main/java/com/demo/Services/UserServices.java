package com.demo.Services;

import com.demo.IO.AppResponse;
import com.demo.IO.LoginRequest;
import com.demo.IO.UserRequest;

public interface UserServices {
    public AppResponse LogIn(LoginRequest request);
    public AppResponse AddUser(UserRequest request);
    public AppResponse UpdateUserName(Long id , String NewName);
    public AppResponse UpdateUserPhone(Long id , String NewPhone);
    public AppResponse UpdateUserPassword(Long id , UserRequest request);
    public AppResponse UpdateUserEmail(Long id , String newEmail);
    public AppResponse UpdateUserGender(Long id, String newGender);
    public AppResponse UpdateUserProfile(Long id, UserRequest request);
    public AppResponse ChangeMyPassword(String email, UserRequest request);
    public AppResponse ResetPasswordByEmailOrPhone(UserRequest request);   
    public AppResponse CheckPhone(String phone);
    public AppResponse CheckEmail(String email);
    public AppResponse CheckAccount(String value);
    public AppResponse DeleteUser(Long id);
    public AppResponse GetUserById(Long id);
    public AppResponse GetUserByEmail(String email);
    public AppResponse GetUserByPhone(String phone);
    public AppResponse GetAllUsers();
}
