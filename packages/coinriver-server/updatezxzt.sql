if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[updatezhzt]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[updatezhzt]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE updatezhzt
	(
	@zh varchar(18),
	@qydm varchar(20)
	)	
 AS
	update zhxx set zxzt=1,zhdlsj=getdate(),qydm=@qydm where zh=@zh
	return 0
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

