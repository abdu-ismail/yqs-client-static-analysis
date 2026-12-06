if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[readlszd]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[readlszd]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE readlszd
	(
	@zh varchar(18),   --1
	@yhkssj varchar(10) output,   --2
	@yhjssj varchar(10) output,    --3
	@yhfy money output,             --4
	@yh int output,                      --5
	@ptfy money output,             --6
	@bsfy money output,            --7
	@yhksjfsj datetime output,     --8 
	@dycdlsj datetime output,     --9
	@yhksqfy money output ,      --10
	@lsjs int output                     --11
	)
	AS
		if exists(select * from zjmzh where zjm=@zh and ((jz=0 and mfkj=0) or (jz=1 and mfkj=1)))
			begin
				if exists(select * from lszd where zh=@zh and zctc=0)
				   begin
					select @yhkssj=yhkssj,@yhjssj=yhjssj,@yhfy=yhfy,@yh=yh,@ptfy=ptfy,@bsfy=bsfy,@yhksjfsj=yhksjfsj,@dycdlsj=kssj,@yhksqfy=yhksqfy,@lsjs=js from lszd where zh=@zh and zctc=0
				   end
				else
				   begin
					select @yhkssj='00:00'
					select @yhjssj='00:00'
					select @yh=0
					select @yhfy=0
					select @ptfy=0
					select @bsfy=0
					select @yhksqfy=0
					select @dycdlsj=getdate()
					select @yhksjfsj=getdate()
					select @lsjs=0
				   end
			end
		else
			begin
				return -101
			end
			
	return 0
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

