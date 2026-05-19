<?php

namespace App\Controller;

use App\Entity\User;
use App\Repository\UserRepository;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api')]
class AuthController extends AbstractController
{
    #[Route('/register', name: 'api_register', methods: ['POST'])]
    public function register(
        Request $request,
        EntityManagerInterface $em,
        UserPasswordHasherInterface $passwordHasher,
        UserRepository $userRepository
    ): JsonResponse {
        $data = json_decode($request->getContent(), true);

        if (!$data) {
            return $this->json(['message' => 'Invalid JSON'], 400);
        }

        if ($userRepository->findOneBy(['email' => $data['email'] ?? null])) {
            return $this->json(['message' => 'Email already used'], 409);
        }

        $user = new User();
        $user->setEmail($data['email']);
        $user->setName($data['name'] ?? null);
        $user->setAge($data['age'] ?? null);
        $user->setSex($data['sex'] ?? null);
        $user->setHeight($data['height'] ?? null);
        $user->setWeight($data['weight'] ?? null);
        $user->setGoal($data['goal'] ?? null);
        $user->setDailyCalories($data['dailyCalories'] ?? null);
        $user->setDailyProtein($data['dailyProtein'] ?? null);

        $hashedPassword = $passwordHasher->hashPassword(
            $user,
            $data['password']
        );

        $user->setPassword($hashedPassword);

        $em->persist($user);
        $em->flush();

        return $this->json([
            'message' => 'User registered successfully',
            'user' => [
                'id' => $user->getId(),
                'name' => $user->getName(),
                'email' => $user->getEmail(),
                'age' => $user->getAge(),
                'sex' => $user->getSex(),
                'height' => $user->getHeight(),
                'weight' => $user->getWeight(),
                'goal' => $user->getGoal(),
                'dailyCalories' => $user->getDailyCalories(),
                'dailyProtein' => $user->getDailyProtein(),
            ],
        ], 201);
    }

    #[Route('/login', name: 'api_login', methods: ['POST'])]
    public function login(
        Request $request,
        UserRepository $userRepository,
        UserPasswordHasherInterface $passwordHasher
    ): JsonResponse {
        $data = json_decode($request->getContent(), true);

        if (!$data) {
            return $this->json(['message' => 'Invalid JSON'], 400);
        }

        $user = $userRepository->findOneBy(['email' => $data['email'] ?? null]);

        if (!$user) {
            return $this->json(['message' => 'Invalid email or password'], 401);
        }

        $isPasswordValid = $passwordHasher->isPasswordValid(
            $user,
            $data['password'] ?? ''
        );

        if (!$isPasswordValid) {
            return $this->json(['message' => 'Invalid email or password'], 401);
        }

        return $this->json([
            'message' => 'Login successful',
            'user' => [
                'id' => $user->getId(),
                'name' => $user->getName(),
                'email' => $user->getEmail(),
                'age' => $user->getAge(),
                'sex' => $user->getSex(),
                'height' => $user->getHeight(),
                'weight' => $user->getWeight(),
                'goal' => $user->getGoal(),
                'dailyCalories' => $user->getDailyCalories(),
                'dailyProtein' => $user->getDailyProtein(),
            ],
        ]);
    }

    #[Route('/profile/{id}', name: 'api_profile', methods: ['GET'])]
    public function profile(int $id, UserRepository $userRepository): JsonResponse
    {
        $user = $userRepository->find($id);

        if (!$user) {
            return $this->json(['message' => 'User not found'], 404);
        }

        return $this->json([
            'id' => $user->getId(),
            'name' => $user->getName(),
            'email' => $user->getEmail(),
            'age' => $user->getAge(),
            'sex' => $user->getSex(),
            'height' => $user->getHeight(),
            'weight' => $user->getWeight(),
            'goal' => $user->getGoal(),
            'dailyCalories' => $user->getDailyCalories(),
            'dailyProtein' => $user->getDailyProtein(),
        ]);
    }
}