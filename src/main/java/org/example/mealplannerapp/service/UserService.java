package org.example.mealplannerapp.service;

import lombok.AllArgsConstructor;
import org.example.mealplannerapp.dto.user.UserDetailsRequest;
import org.example.mealplannerapp.dto.user.UserDetailsResponse;
import org.example.mealplannerapp.entity.User;
import org.example.mealplannerapp.exception.ResourceNotFoundException;
import org.example.mealplannerapp.mapper.UserMapper;
import org.example.mealplannerapp.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * A service responsible for viewing and editing user account details.
 */
@Service
@AllArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final UserMapper userMapper;

    @Transactional
    public UserDetailsResponse editUserDetails(
            Long userId, UserDetailsRequest request
    ) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Requested user (id: " + userId + ") not found."));
        userMapper.update(user, request);
        return userMapper.toResponse(user);
    }

    @Transactional(readOnly = true)
    public UserDetailsResponse retrieveUserDetails(
            User user
    ) {
        return userMapper.toResponse(user);
    }
}
