<?php

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
class NutritionLog
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 150)]
    private ?string $foodName = null;

    #[ORM\Column]
    private ?int $calories = null;

    #[ORM\Column(nullable: true)]
    private ?int $protein = null;

    #[ORM\Column(nullable: true)]
    private ?int $carbs = null;

    #[ORM\Column(nullable: true)]
    private ?int $fat = null;

    #[ORM\Column(nullable: true)]
    private ?int $quantity = null;

    #[ORM\Column]
    private ?\DateTimeImmutable $logDate = null;

    #[ORM\ManyToOne(targetEntity: User::class)]
    #[ORM\JoinColumn(nullable: false)]
    private ?User $user = null;

    public function getId(): ?int { return $this->id; }

    public function getFoodName(): ?string { return $this->foodName; }
    public function setFoodName(string $foodName): static { $this->foodName = $foodName; return $this; }

    public function getCalories(): ?int { return $this->calories; }
    public function setCalories(int $calories): static { $this->calories = $calories; return $this; }

    public function getProtein(): ?int { return $this->protein; }
    public function setProtein(?int $protein): static { $this->protein = $protein; return $this; }

    public function getCarbs(): ?int { return $this->carbs; }
    public function setCarbs(?int $carbs): static { $this->carbs = $carbs; return $this; }

    public function getFat(): ?int { return $this->fat; }
    public function setFat(?int $fat): static { $this->fat = $fat; return $this; }

    public function getQuantity(): ?int { return $this->quantity; }
    public function setQuantity(?int $quantity): static { $this->quantity = $quantity; return $this; }

    public function getLogDate(): ?\DateTimeImmutable { return $this->logDate; }
    public function setLogDate(\DateTimeImmutable $logDate): static { $this->logDate = $logDate; return $this; }

    public function getUser(): ?User { return $this->user; }
    public function setUser(?User $user): static { $this->user = $user; return $this; }
}