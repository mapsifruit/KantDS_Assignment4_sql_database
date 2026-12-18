/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 4. 판매 실적 분석을 위한 데이터셋 구성 및 검증
===============================================================================

[과제 개요 및 실무 시나리오]
판매 거래와 제품·제품군·거래처·영업부서 정보를 결합하고 분석용 View를 구성합니다.

[과제 목표]
복수 테이블 JOIN, View 생성 및 데이터 정합성 검증

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 테이블: sales, products, product_groups, customers, sales_departments

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
===============================================================================
*/

/* ============================================================================
문제 4-1. 판매 실적 분석을 위한 데이터셋 구성 및 검증
===============================================================================
[필수 요구사항]
1. sales를 기준으로 products, product_groups, customers, sales_departments를 결합하세요. PK와 FK를 확인하여 JOIN 조건을 작성하세요.
2. 공통 기간 및 반품 제외 조건을 적용하세요.
3. 다음 14개 컬럼을 출력하세요.
   sale_id, sale_date, product_id, product_name, product_group_name,
   sales_dept_id, sales_dept_name, customer_name, customer_type,
   customer_region, sales_type, quantity, sale_amount, payment_status
4. 조회 쿼리를 base_sales라는 View로 생성하세요.
5. View 조회 결과를 sale_date 오름차순, sale_id 오름차순으로 정렬하세요.
6. 아래 검증 항목을 SQL로 확인하세요.

[참고 SQL]
INNER JOIN, LEFT JOIN, WHERE, CREATE VIEW, COUNT(*), COUNT(DISTINCT ...), IS NULL, SUM()
===============================================================================
*/

-- 4-1. View 생성 SQL 작성
create view base_sales as
select 
	s.sale_id,
	s.sale_date,
	s.product_id,
	p.product_name,
	pg.product_group_name,
	sd.sales_dept_id,
	sd.sales_dept_name,
	c.customer_name,
	c.customer_type,
	c.customer_region,
	s.sales_type,
	s.quantity,
	s.sale_amount,
	s.payment_status
from sales as s
	join products as p
	on s.product_id = p.product_id
	join product_groups as pg
	on p.product_group_id = pg.product_group_id
	join customers as c
	on s.customer_id = c.customer_id
	join sales_departments as sd
	on s.sales_dept_id = sd.sales_dept_id
where s.sale_date >= '2025-04-01' and s.sale_date < '2025-07-01' and s.sales_type != '반품';

-- View 조회 및 정렬 SQL 작성


-- 검증 1. 결합 전 거래 건수 (동일 기간 및 반품 제외 조건)
select count(*)
from sales
where sale_date >= '2025-04-01' and sale_date < '2025-07-01' and sales_type != '반품';

-- 검증 2. 결합 후 거래 건수
select count(*)
from base_sales

-- 검증 3. 전체 행 수와 고유 sale_id 개수 비교
select count(distinct sale_id)
from base_sales

-- 검증 4. 제품명, 제품군명, 거래처명, 영업부서명, 판매금액의 NULL 건수
SELECT * 
FROM base_sales 
WHERE product_name IS NULL
   OR product_group_name IS NULL
   OR sales_dept_name IS NULL
   or customer_name IS NULL
   OR sale_amount IS NULL;


-- 검증 5. 동일 조건의 결합 전후 판매금액 합계 비교
select sum(sale_amount)
from sales
where sale_date >= '2025-04-01' and sale_date < '2025-07-01' and sales_type != '반품';

select sum(sale_amount)
from base_sales
where sale_date >= '2025-04-01' and sale_date < '2025-07-01' and sales_type != '반품';

/* ============================================================================
[필수 설명 및 결과 해석]
1. 각 JOIN 키를 선택한 이유를 PK/FK 관계 중심으로 설명하세요.
답변: 


from sales as s

sales를 기준으로 하여 

join products as p
on s.product_id = p.product_id

products테이블이 product_id를 기본키로 가지며 sales에서 이 키를 외래키로 참조한다.


join product_groups as pg
on p.product_group_id = pg.product_group_id

product_groups은 product_group_id를 기본키로 가지며 product에서 이 키를 외래키로 참조한다.

join customers as c
on s.customer_id = c.customer_id

customers는 cutomer_id를 기본키로 가지며 sales에서 이 키를 외래키로 참조한다

join sales_departments as sp
on s.sales_dept_id = sp.sales_dept_id

sales_departments는 sales_dept_id를 기본키로 가지며 sales에서 이 키를 외래키로 참조한다.

2. INNER JOIN 또는 LEFT JOIN 선택 이유와 분석 목적에 대한 적합성을 설명하세요.
답변: inner join을 골랐다. 그 이유는 left join 시 구문 기준 왼쪽 테이블의 키를 기준으로 테이블을 합치기에
오른쪽 테이블에 그 키가 없다면 null값을 가지며 합쳐지기에 데이터 분석시에 장애가 발생한다.

3. 반품 제외 이유와 반품 포함 시 판매금액의 의미를 설명하세요.
답변: 반품을 포함한 채 판매금액에 관한 총합이나 평균과 같은 수치를 계산하면
반품되어 실제 매출에서 빠지게 되었음에도 계산 상 매출 금액에 포함되기에 이를 제외해줘야한다.

4. 실제 검증 수치를 근거로 거래 누락 및 중복 여부를 판단하세요.
답변: 
'반품'조건의 거래를 제외하였고, null값을 가지는 데이터 행이 없기에 누락된 거래가 없다고 볼 수 있다.
base_sales의 전체 행 수와 고유 sale_id 개수 비교하여 둘이 같음으로써 중복기록된 거래가 없다고 볼 수 있다.
===============================================================================
*/

/*
[제출 전 확인]
[ ] 5개 테이블을 정확한 키로 결합했다.
[ ] 제품과 제품군의 연결 관계를 확인했다.
[ ] 기간 및 반품 제외 조건과 14개 컬럼을 충족했다.
[ ] base_sales를 생성하고 지정된 순서로 조회했다.
[ ] 거래 단위, 중복, NULL, 판매금액 합계를 검증했다.
[ ] 실제 수치와 JOIN 및 필터링 선택 근거를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
