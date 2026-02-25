package com.example.demo.kafka;


import com.example.demo.model.User;
import com.example.demo.repository.UserRepository;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
public class KafkaConsumer {

    @Autowired
    private UserRepository userRepository;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @KafkaListener(topics = "dbserver1.mydb.users", groupId = "my-group")
    public void listen(String message) {
        System.out.println("Received Message: " + message);
        
        try {
            // Parse the message to extract user data
            User user = parseMessageToUser(message);
            
            // Save to database
            userRepository.save(user);
            System.out.println("User saved: " + user);
        } catch (JsonProcessingException e) {
            System.err.println("Error parsing message: " + e.getMessage());
        }
    }

    private User parseMessageToUser(String message) throws JsonProcessingException {
        // Assuming the message is in JSON format
        return objectMapper.readValue(message, User.class);
    }
}